package app.vpnclient.core

import android.content.Context
import app.vpnclient.R
import android.net.IpPrefix
import android.net.VpnService
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.ParcelFileDescriptor
import android.util.Log
import io.nekohasekai.libbox.InterfaceUpdateListener
import org.json.JSONArray
import org.json.JSONObject
import java.io.File
import java.net.InetAddress
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale
import java.util.concurrent.Executors
import java.util.concurrent.ScheduledFuture
import java.util.concurrent.TimeUnit

/**
 * The OpenVPN 3 engine: a second core next to sing-box, used only for OpenVPN (.ovpn) profiles and only in builds
 * where the OpenVPN engine is switched on (flag `openvpn_enabled`, or the `-OpenVpn` test build).
 *
 * It owns one VPN tunnel by itself: the OpenVPN 3 core describes the interface through the tun-builder callbacks
 * of [OpenVpnHost], this class turns them into a [VpnService.Builder], hands the TUN file descriptor to the core,
 * and reports real core events (not guesses) to [Tunnel] through [Listener]. Kotlin written for this app.
 *
 * Threading: [run] blocks on the calling (worker) thread; [stop], network callbacks and the stats timer run on others.
 */
class OpenVpnEngine(
    private val service: VpnService,
    private val listener: Listener,
) : OpenVpnHost, StatsConsumer {

    interface Listener {
        /**
         * The core reports a working tunnel (the app still runs its own health check). [allTraffic] is true when the
         * server (or the profile) sends ALL IPv4 traffic through the tunnel; otherwise it is a split tunnel and the
         * app's health check (a request to the Internet) does not go through it, so it cannot prove anything.
         */
        fun onConnected(allTraffic: Boolean)

        /** The core lost the connection and retries by itself. */
        fun onReconnecting()
    }

    /** Why a session ended without a stop request: the core's event / status name and its text. */
    data class Failure(val code: String, val detail: String)

    /** One start request, as the app (Dart) sends it. */
    data class Request(
        val profile: String,
        val username: String,
        val password: String,
        val mtu: Int,
        val includeApps: List<String>,
        val excludeApps: List<String>,
        val dns: List<String>,
        val detailed: Boolean,
        val connTimeout: Int,
        val name: String,
    ) {
        companion object {
            fun parse(json: String): Request {
                val j = JSONObject(json)
                fun list(key: String): List<String> =
                    j.optJSONArray(key)?.let { a -> (0 until a.length()).map { a.getString(it) } } ?: emptyList()
                return Request(
                    profile = j.getString("ovpn"),
                    username = j.optString("username"),
                    password = j.optString("password"),
                    mtu = j.optInt("mtu", 0),
                    includeApps = list("include"),
                    excludeApps = list("exclude"),
                    dns = list("dns"),
                    detailed = j.optBoolean("detailed", false),
                    connTimeout = j.optInt("connTimeout", 30),
                    name = j.optString("name"),
                )
            }

            fun toJson(r: Request): String = JSONObject()
                .put("ovpn", r.profile).put("username", r.username).put("password", r.password)
                .put("mtu", r.mtu).put("include", JSONArray(r.includeApps)).put("exclude", JSONArray(r.excludeApps))
                .put("dns", JSONArray(r.dns)).put("detailed", r.detailed).put("connTimeout", r.connTimeout)
                .put("name", r.name).toString()
        }
    }

    companion object {
        private const val TAG = "OpenVpnEngine"
        private val timeFormat = ThreadLocalFormat()

        /** The core's options for [request], as "key=value" strings (parsed in ovpn_engine.cpp, make_config). */
        fun options(
            request: Request,
            sdk: Int = Build.VERSION.SDK_INT,
            release: String = Build.VERSION.RELEASE,
            gui: String = "android",
        ): Array<String> =
            arrayOf(
                "gui=$gui 1",
                "platform=Android $release",
                "conn_timeout=${request.connTimeout}",
                // Android 13+ can exclude routes itself; older versions need the core to compute include-only routes
                "route_emulation=${if (sdk >= 33) 0 else 1}",
                "tls_min=default",
                "cert_profile=legacy-default",
                "compression=no",
                "nonpreferred_dc=1",
            )

        /** Network address of [address]/[prefix] (VpnService.Builder wants no host bits). */
        fun canonical(address: String, prefix: Int): String {
            val bytes = InetAddress.getByName(address).address
            var bits = prefix
            for (i in bytes.indices) {
                val keep = bits.coerceIn(0, 8)
                bytes[i] = (bytes[i].toInt() and (0xFF shl (8 - keep)) and 0xFF).toByte()
                bits -= 8
            }
            return InetAddress.getByAddress(bytes).hostAddress ?: address
        }

        private class ThreadLocalFormat : ThreadLocal<SimpleDateFormat>() {
            override fun initialValue() = SimpleDateFormat("yyyy-MM-dd HH:mm:ss", Locale.US)
        }
    }

    private val main = Handler(Looper.getMainLooper())
    private val timer = Executors.newSingleThreadScheduledExecutor { r -> Thread(r, "ovpn-stats").apply { isDaemon = true } }

    @Volatile private var request: Request? = null
    @Volatile private var stopRequested = false
    @Volatile private var finished = false
    @Volatile private var failure: Failure? = null
    private var logFile: File? = null

    // tun description (all on the connect thread)
    private var builder: VpnService.Builder? = null
    private var hasV4 = false
    private var hasV6 = false
    private var reroute4 = false
    private var reroute6 = false
    private var dnsCount = 0

    // network handling
    private var baseline: String? = null
    private var currentIface: String? = null
    private var paused = false

    // stats
    private var statsJob: ScheduledFuture<*>? = null
    private var lastIn = 0L
    private var lastOut = 0L
    private var lastAt = 0L

    /** Runs the session; returns null after a stop request, else why it ended. Call on a worker thread. */
    fun run(request: Request, logDir: File?): Failure? {
        this.request = request
        logFile = logDir?.let { File(it, "core.log") }
        line("INFO", "OpenVPN 3 engine starting (${runCatching { OpenVpnNative.nativeVersion() }.getOrDefault("?")})")
        NetworkMonitor.setListener(networkListener)
        restart(StatsPolicy.intervalMs)
        val result = try {
            if (stopRequested) "" else OpenVpnNative.nativeConnect(
                this, request.profile, request.username, request.password,
                options(request, gui = service.getString(R.string.app_short_name).replace(Regex("[^A-Za-z0-9._-]"), "").ifEmpty { "android" }),
            )
        } finally {
            finished = true
            statsJob?.cancel(false)
            NetworkMonitor.setListener(null)
            timer.shutdown()
        }
        if (stopRequested) return null
        return failure ?: Failure(
            code = result.substringBefore(':', "ENDED").trim().ifEmpty { "ENDED" },
            detail = result.ifEmpty { "the session ended" },
        )
    }

    /** Asks the core to disconnect; safe to call from any thread, repeatedly. */
    fun stop() {
        stopRequested = true
        if (!OpenVpnNative.available) return
        runCatching { OpenVpnNative.nativeStop() }
        // the core may not be running yet (a stop right after the start request): ask again for a few seconds
        var tries = 0
        val again = object : Runnable {
            override fun run() {
                if (finished || ++tries > 25) return
                runCatching { OpenVpnNative.nativeStop() }
                main.postDelayed(this, 200)
            }
        }
        main.postDelayed(again, 200)
    }

    // ── network changes ─────────────────────────────────────────────────────

    private val networkListener = object : InterfaceUpdateListener {
        override fun updateDefaultInterface(interfaceName: String, interfaceIndex: Int, isExpensive: Boolean, isConstrained: Boolean) {
            if (finished || stopRequested) return
            if (interfaceName.isEmpty()) {
                // no network at all: stop the core's retries until one is back
                if (!paused && baseline != null) {
                    paused = true
                    line("INFO", "network lost, pausing")
                    runCatching { OpenVpnNative.nativePause("network lost") }
                }
                return
            }
            if (baseline == null) { // the first report only says where we start from
                baseline = interfaceName
                currentIface = interfaceName
                return
            }
            applyUnderlyingNetwork()
            if (paused) {
                paused = false
                currentIface = interfaceName
                line("INFO", "network back on $interfaceName, resuming")
                runCatching { OpenVpnNative.nativeResume() }
            } else if (interfaceName != currentIface) {
                currentIface = interfaceName
                line("INFO", "network changed to $interfaceName, reconnecting")
                runCatching { OpenVpnNative.nativeReconnect(0) }
            }
        }

        override fun updateNetworkPath(networkPath: String) {}
    }

    private fun applyUnderlyingNetwork() {
        val net = NetworkMonitor.defaultNetwork ?: return
        runCatching { service.setUnderlyingNetworks(arrayOf(net)) }
    }

    // ── stats (StatsPolicy pace) ────────────────────────────────────────────

    /** [StatsPolicy] tells the pace: 1 s on screen, slower elsewhere, 0 = stopped. Counters are cumulative. */
    @Synchronized
    override fun restart(intervalMs: Long) {
        statsJob?.cancel(false)
        statsJob = null
        if (intervalMs <= 0 || finished || timer.isShutdown) return
        statsJob = timer.scheduleWithFixedDelay({ runCatching { tick() } }, 0, intervalMs, TimeUnit.MILLISECONDS)
    }

    private fun tick() {
        if (Tunnel.snapshot.state != Tunnel.State.CONNECTED) return
        val s = OpenVpnNative.nativeStats()
        if (s.size < 4) return
        val now = System.currentTimeMillis()
        val down = s[0]
        val up = s[1]
        val dt = (now - lastAt).coerceAtLeast(1)
        val downRate = if (lastAt == 0L) 0 else ((down - lastIn) * 1000 / dt).coerceAtLeast(0)
        val upRate = if (lastAt == 0L) 0 else ((up - lastOut) * 1000 / dt).coerceAtLeast(0)
        lastIn = down
        lastOut = up
        lastAt = now
        Tunnel.update {
            if (it.state != Tunnel.State.CONNECTED) it else it.copy(
                trafficAvailable = true, uplink = upRate, downlink = downRate, uplinkTotal = up, downlinkTotal = down,
            )
        }
    }

    // ── OpenVpnHost: events and log ─────────────────────────────────────────

    override fun onEvent(name: String, info: String, error: Boolean, fatal: Boolean) {
        line(if (error) "ERROR" else "INFO", "event $name${if (info.isNotEmpty()) ": $info" else ""}")
        if (fatal && failure == null) failure = Failure(name, info)
        when (name) {
            "CONNECTED" -> {
                paused = false
                listener.onConnected(reroute4)
                runCatching {
                    val ci = OpenVpnNative.nativeConnectionInfo()
                    if (ci.size >= 8) {
                        line(
                            "INFO",
                            "connected to ${ci[0]}:${ci[1]} ${ci[2]}, tunnel ${ci[4]} mtu ${ci[6]}, " +
                                if (reroute4) "all IPv4 traffic goes through the tunnel" else "split tunnel (only the routes the server pushed)",
                        )
                    }
                }
            }
            "RECONNECTING", "TRANSPORT_ERROR", "TUN_ERROR", "CLIENT_RESTART" -> if (!stopRequested) listener.onReconnecting()
        }
    }

    override fun onLog(text: String) {
        val t = text.trim()
        if (t.isEmpty()) return
        val bad = Regex("error|fail|invalid|reject|refus|denied|timeout|unsupported", RegexOption.IGNORE_CASE).containsMatchIn(t)
        if (bad) line("ERROR", t) else if (request?.detailed == true) line("INFO", t)
    }

    private fun line(level: String, text: String) {
        Log.d(TAG, "$level $text")
        val f = logFile ?: return
        runCatching {
            f.parentFile?.mkdirs()
            f.appendText("${timeFormat.get()!!.format(Date())} $level openvpn3: $text\n")
        }
    }

    // ── OpenVpnHost: tun builder ────────────────────────────────────────────

    override fun tunNew(): Boolean {
        val r = request ?: return false
        hasV4 = false; hasV6 = false; reroute4 = false; reroute6 = false; dnsCount = 0
        builder = service.Builder().setSession(r.name.ifBlank { "VPN" }).also {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) it.setMetered(false)
        }
        return true
    }

    override fun tunRemoteAddress(address: String, ipv6: Boolean): Boolean = true // the control socket is protected instead

    override fun tunAddress(address: String, prefix: Int, ipv6: Boolean): Boolean = guard("address $address/$prefix") {
        builder!!.addAddress(address, prefix)
        if (ipv6) hasV6 = true else hasV4 = true
    }

    override fun tunRerouteGateway(ipv4: Boolean, ipv6: Boolean): Boolean = guard("default route") {
        if (ipv4) { builder!!.addRoute("0.0.0.0", 0); reroute4 = true }
        if (ipv6) { builder!!.addRoute("::", 0); reroute6 = true }
    }

    override fun tunRoute(address: String, prefix: Int, ipv6: Boolean, exclude: Boolean): Boolean {
        val b = builder ?: return false
        return guard("route $address/$prefix") {
            val net = canonical(address, prefix)
            if (!exclude) {
                b.addRoute(net, prefix)
                // "def1" style (0.0.0.0/1 + 128.0.0.0/1) and a plain default route both capture all IPv4 traffic
                if (!ipv6 && prefix <= 1) reroute4 = true
            } else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                b.excludeRoute(IpPrefix(InetAddress.getByName(net), prefix))
            } // else: older Android cannot exclude; the core computed include-only routes (route_emulation=1)
        }
    }

    override fun tunDns(address: String): Boolean = guard("dns $address") {
        builder!!.addDnsServer(address)
        dnsCount++
    }

    override fun tunSearchDomain(domain: String): Boolean = guard("search domain") { builder!!.addSearchDomain(domain) }

    override fun tunMtu(mtu: Int): Boolean = guard("mtu $mtu") {
        val own = request?.mtu ?: 0
        builder!!.setMtu(if (own in 576..9000) own else mtu)
    }

    override fun tunSessionName(name: String): Boolean = guard("session name") {
        builder!!.setSession(request?.name?.ifBlank { null } ?: name)
    }

    override fun tunAllowFamily(family: Int, allow: Boolean): Boolean = guard("allow family") {
        if (allow) builder!!.allowFamily(if (family == 6) android.system.OsConstants.AF_INET6 else android.system.OsConstants.AF_INET)
    }

    override fun tunEstablish(): Int {
        val b = builder ?: return -1
        val r = request ?: return -1
        return try {
            // Nothing leaks around the tunnel: DNS the server did not push goes to the app's chosen resolver, and a
            // tunnel without IPv6 sinks IPv6 instead of letting it out of the VPN.
            if (reroute4 && dnsCount == 0) {
                val dns = r.dns.ifEmpty { listOf("1.1.1.1") }
                dns.forEach { runCatching { b.addDnsServer(it) } }
                line("INFO", "the server pushed no DNS, using ${dns.joinToString()}")
            }
            if (reroute4 && !hasV6) {
                runCatching {
                    b.addAddress("fd15:53b6:dd1c::1", 128)
                    b.addRoute("::", 0)
                }
            }
            val apps = r.includeApps
            if (apps.isNotEmpty()) {
                apps.forEach { runCatching { b.addAllowedApplication(it) } } // not installed: skipped
            } else {
                r.excludeApps.forEach { runCatching { b.addDisallowedApplication(it) } }
            }
            NetworkMonitor.defaultNetwork?.let { runCatching { b.setUnderlyingNetworks(arrayOf(it)) } }
            val pfd: ParcelFileDescriptor = b.establish() ?: return -1
            // the core owns (and closes) the descriptor from here on
            pfd.detachFd()
        } catch (e: Throwable) {
            line("ERROR", "could not create the tunnel: ${e.message}")
            -1
        } finally {
            builder = null
        }
    }

    override fun tunTeardown(disconnect: Boolean) {
        builder = null
    }

    override fun protectSocket(fd: Int): Boolean = service.protect(fd)

    private inline fun guard(what: String, block: () -> Unit): Boolean = try {
        block()
        true
    } catch (e: Throwable) {
        line("ERROR", "tun builder: $what failed: ${e.message}")
        false
    }
}
