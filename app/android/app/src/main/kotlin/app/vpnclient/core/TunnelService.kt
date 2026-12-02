// VPN service around the sing-box core (libbox).
// openTun / platform parts adapted from sing-box-for-android (VPNService, BoxService,
// PlatformInterfaceWrapper), GPL-3.0, (C) SagerNet. Simplified: one profile, no root,
// per-app split from the config's include/exclude_package, no system HTTP proxy.
package app.vpnclient.core

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.net.IpPrefix
import android.net.VpnService
import android.os.Build
import android.os.ParcelFileDescriptor
import android.util.Log
import app.vpnclient.MainActivity
import app.vpnclient.R
import io.nekohasekai.libbox.BridgeOptions
import io.nekohasekai.libbox.BridgeSession
import io.nekohasekai.libbox.CommandServer
import io.nekohasekai.libbox.CommandServerHandler
import io.nekohasekai.libbox.ConnectionOwner
import io.nekohasekai.libbox.InterfaceUpdateListener
import io.nekohasekai.libbox.Libbox
import io.nekohasekai.libbox.LocalDNSTransport
import io.nekohasekai.libbox.NeighborUpdateListener
import io.nekohasekai.libbox.NetworkInterfaceIterator
import io.nekohasekai.libbox.OverrideOptions
import io.nekohasekai.libbox.PlatformInterface
import io.nekohasekai.libbox.PlatformUser
import io.nekohasekai.libbox.RoutePrefix
import io.nekohasekai.libbox.ShellSession
import io.nekohasekai.libbox.StringIterator
import io.nekohasekai.libbox.SystemProxyStatus
import io.nekohasekai.libbox.TunOptions
import io.nekohasekai.libbox.WIFIState
import io.nekohasekai.xraywrap.Protector
import io.nekohasekai.xraywrap.Xraywrap
import java.io.File
import java.net.InetAddress
import java.util.concurrent.Executors
import io.nekohasekai.libbox.Notification as BoxNotification

class TunnelService : VpnService(), PlatformInterface, CommandServerHandler {
    companion object {
        private const val TAG = "TunnelService"
        const val EXTRA_CONFIG = "config"
        const val EXTRA_NAME = "name"
        const val EXTRA_XRAY = "xray"
        const val EXTRA_ENGINE = "engine"
        const val ENGINE_SING_BOX = "sing-box"

        /** The OpenVPN 3 engine; [config] is then the OpenVpnEngine.Request JSON, not a sing-box config. */
        const val ENGINE_OPENVPN3 = "openvpn3"
        private const val CHANNEL = "tunnel"
        private const val NOTIFICATION_ID = 1

        /**
         * [xray]: Xray config for servers sing-box cannot speak (local SOCKS bridges), or null.
         * [engine]: [ENGINE_SING_BOX] (default) or [ENGINE_OPENVPN3].
         */
        fun start(context: Context, config: String, name: String, xray: String?, engine: String = ENGINE_SING_BOX) {
            val i = Intent(context, TunnelService::class.java)
                .setAction(Actions.of(context, "START")).putExtra(EXTRA_CONFIG, config).putExtra(EXTRA_NAME, name)
                .putExtra(EXTRA_XRAY, xray).putExtra(EXTRA_ENGINE, engine)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) context.startForegroundService(i) else context.startService(i)
        }

        fun stop(context: Context) {
            context.startService(Intent(context, TunnelService::class.java).setAction(Actions.of(context, "STOP")))
        }
    }

    private val worker = Executors.newSingleThreadExecutor()
    private var commandServer: CommandServer? = null
    private var tunFd: ParcelFileDescriptor? = null
    private var statusClient: StatusClient? = null
    private var profileName = ""

    /** The OpenVPN 3 engine while it runs (null with sing-box). */
    @Volatile private var ovpn: OpenVpnEngine? = null
    @Volatile private var ovpnActive = false
    @Volatile private var singBoxUsed = false
    @Volatile private var ovpnStopWanted = false

    /** Keeps Xray's own server connections out of the tunnel (no loop). */
    private val xrayProtector = object : Protector {
        override fun protect(fd: Int): Boolean = this@TunnelService.protect(fd)
    }

    private val main = android.os.Handler(android.os.Looper.getMainLooper())

    override fun onCreate() {
        super.onCreate()
        CrashLog.install(this)
        // the user's choice survives the app being closed: the service reads it itself
        StatsPolicy.backgroundFloorMs = if (Surfaces.speeds(this)) NotificationText.SPEED_MIN_INTERVAL_MS else 0L
        Tunnel.notificationHook = { snap -> onSnapshot(snap) }
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        Tunnel.appContext = applicationContext
        when (intent?.action) {
            Actions.of(this, "STOP") -> stopTunnel(null)
            // the notification was swiped away (Android 14 allows that): put it back while the tunnel is up
            Actions.of(this, "REPOST") -> when (Tunnel.snapshot.state) {
                Tunnel.State.CONNECTED -> showNotification(connected = true)
                Tunnel.State.CONNECTING -> showNotification(connected = false)
                else -> {}
            }
            Actions.of(this, "START") -> {
                val config = intent.getStringExtra(EXTRA_CONFIG)
                profileName = intent.getStringExtra(EXTRA_NAME) ?: ""
                if (config.isNullOrBlank()) {
                    Tunnel.set(Tunnel.State.FAILED, "empty configuration")
                    stopSelf()
                } else {
                    val xray = intent.getStringExtra(EXTRA_XRAY)?.takeIf { it.isNotBlank() }
                    val engine = intent.getStringExtra(EXTRA_ENGINE)?.takeIf { it.isNotBlank() } ?: ENGINE_SING_BOX
                    // Kept (encrypted) so Android's "Always-on VPN" can start the same connection
                    // after a reboot, without the app being opened.
                    runCatching { SavedProfile.save(this, config, xray, profileName, engine) }
                        .onFailure { Log.w(TAG, "could not save the profile for always-on", it) }
                    startTunnel(config, xray, engine)
                }
            }
            SERVICE_INTERFACE -> {
                // Started by the system (Always-on VPN): use the last connection, if any.
                val saved = runCatching { SavedProfile.load(this) }.getOrNull()
                if (saved == null) {
                    stopSelf() // nothing to connect with: never pretend to be connected
                } else {
                    profileName = saved.name
                    startTunnel(saved.config, saved.xray, saved.engine)
                }
            }
            else -> stopSelf() // restarted by the system without a profile: never pretend to be connected
        }
        return START_NOT_STICKY
    }

    private fun startTunnel(config: String, xray: String?, engine: String = ENGINE_SING_BOX) {
        val s = Tunnel.snapshot.state
        if (s == Tunnel.State.CONNECTING || s == Tunnel.State.CONNECTED) {
            // Clean engine handoff: tear down any existing core/TUN before launching the new engine
            // so switching between sing-box/Xray and OpenVPN never causes overlapping TUN interfaces.
            Log.i(TAG, "switching tunnel engine to $engine; cleaning up previous session first")
            if (ovpnActive) {
                ovpnStopWanted = true
                runCatching { ovpn?.stop() }
                ovpn = null
                ovpnActive = false
                StatsPolicy.client = null
                NetworkMonitor.stop()
            }
            if (singBoxUsed || commandServer != null || tunFd != null) {
                runCatching { cleanup() }
                singBoxUsed = false
            }
        }
        if (engine == ENGINE_OPENVPN3) {
            startOpenVpn(config)
            return
        }
        singBoxUsed = true
        Tunnel.update { Tunnel.Snapshot(Tunnel.State.CONNECTING, profileName = profileName, engine = ENGINE_SING_BOX) }
        showNotification(connected = false)
        worker.execute {
            try {
                synchronized(Core.lock) {
                    Core.setup(this)
                    NetworkMonitor.start(this)
                    if (xray != null) {
                        // Xray first: sing-box's SOCKS outbounds point at its local inbounds.
                        Xraywrap.setProtector(xrayProtector)
                        Xraywrap.start(xray)
                    }
                    val server = CommandServer(this, this)
                    server.start()
                    commandServer = server
                    server.startOrReloadService(config, OverrideOptions())
                }
                Tunnel.set(Tunnel.State.CONNECTED)
                showNotification(connected = true)
                statusClient = StatusClient().also {
                    it.connect()
                    StatsPolicy.client = it
                }
            } catch (e: Throwable) {
                Log.e(TAG, "start failed", e)
                cleanup()
                Tunnel.set(Tunnel.State.FAILED, e.message ?: e.toString())
                stopForegroundCompat()
                stopSelf()
            }
        }
    }

    private fun stopTunnel(error: String?) {
        val s = Tunnel.snapshot.state
        if (s == Tunnel.State.DISCONNECTED || s == Tunnel.State.FAILED) {
            stopSelf()
            return
        }
        Tunnel.set(Tunnel.State.DISCONNECTING)
        if (ovpnActive) {
            // OpenVPN 3: the session thread is blocked inside the core; ask it to end, it reports the result itself
            ovpnStopWanted = true
            ovpn?.stop()
            main.postDelayed({
                if (Tunnel.snapshot.state == Tunnel.State.DISCONNECTING) {
                    Log.w(TAG, "OpenVPN core close took > 8 s, ending the service anyway")
                    ovpnActive = false
                    ovpn = null
                    StatsPolicy.client = null
                    NetworkMonitor.stop()
                    Tunnel.set(Tunnel.State.DISCONNECTED)
                    stopForegroundCompat()
                    stopSelf()
                }
            }, 8_000)
            return
        }
        worker.execute {
            runCatching { cleanup() }.onFailure { Log.e(TAG, "cleanup failed", it) }
            if (Tunnel.snapshot.state == Tunnel.State.DISCONNECTING) {
                if (error == null) Tunnel.set(Tunnel.State.DISCONNECTED) else Tunnel.set(Tunnel.State.FAILED, error)
            }
            stopForegroundCompat()
            stopSelf()
        }
        // Watchdog: if the core takes too long to close, the app must not stay "disconnecting"
        // forever (dead button). The close goes on in the background; the service ends now.
        main.postDelayed({
            if (Tunnel.snapshot.state == Tunnel.State.DISCONNECTING) {
                Log.w(TAG, "core close took > 8 s, ending the service anyway")
                Tunnel.set(Tunnel.State.DISCONNECTED)
                stopForegroundCompat()
                stopSelf()
            }
        }, 8_000)
    }

    // ── OpenVPN 3 engine ────────────────────────────────────────────────────

    /** Runs one OpenVPN 3 session on its own thread (the core call blocks until the session ends). */
    private fun startOpenVpn(config: String) {
        ovpnActive = true
        ovpnStopWanted = false
        Tunnel.update { Tunnel.Snapshot(Tunnel.State.CONNECTING, profileName = profileName, engine = ENGINE_OPENVPN3) }
        showNotification(connected = false)
        Thread({
            var failure: OpenVpnEngine.Failure? = null
            try {
                if (!OpenVpnNative.available) {
                    failure = OpenVpnEngine.Failure("ENGINE_MISSING", "the OpenVPN engine is not part of this build")
                } else {
                    val request = OpenVpnEngine.Request.parse(config)
                    NetworkMonitor.start(this)
                    val engine = OpenVpnEngine(this, object : OpenVpnEngine.Listener {
                        override fun onConnected(allTraffic: Boolean) {
                            if (Tunnel.snapshot.state == Tunnel.State.CONNECTING) {
                                Tunnel.update { it.copy(fullTunnel = allTraffic) }
                                Tunnel.set(Tunnel.State.CONNECTED)
                            }
                            showNotification(connected = true)
                        }

                        override fun onReconnecting() {
                            showNotification(connected = false)
                        }
                    })
                    ovpn = engine
                    StatsPolicy.client = engine
                    if (ovpnStopWanted) engine.stop()
                    failure = engine.run(request, File(filesDir, "logs"))
                }
            } catch (e: Throwable) {
                Log.e(TAG, "OpenVPN session failed", e)
                failure = OpenVpnEngine.Failure("EXCEPTION", e.message ?: e.toString())
            } finally {
                ovpn = null
                StatsPolicy.client = null
                NetworkMonitor.stop()
                ovpnActive = false
            }
            val f = failure
            if (f == null || ovpnStopWanted) {
                Tunnel.set(Tunnel.State.DISCONNECTED)
            } else {
                Tunnel.set(Tunnel.State.FAILED, f.detail, f.code)
            }
            stopForegroundCompat()
            stopSelf()
        }, "ovpn-session").start()
    }

    private fun cleanup() {
        statusClient?.disconnect()
        statusClient = null
        StatsPolicy.client = null
        ovpn?.let {
            ovpnStopWanted = true
            runCatching { it.stop() }
        }
        ovpn = null
        ovpnActive = false
        tunFd?.let { runCatching { it.close() } }
        tunFd = null
        commandServer?.let { server ->
            runCatching { server.closeService() }
            runCatching { server.close() }
        }
        commandServer = null
        singBoxUsed = false
        runCatching { Xraywrap.stop() }
        runCatching { Xraywrap.setProtector(null) }
        NetworkMonitor.stop()
    }

    override fun onRevoke() {
        // Another VPN took over, or the user revoked us in system settings.
        stopTunnel(null)
    }

    override fun onDestroy() {
        Tunnel.notificationHook = null
        main.removeCallbacksAndMessages(null)
        // never close the core on the main thread (it can take a moment: "not responding")
        ovpn?.stop()
        // (an OpenVPN 3 session never loads the Go cores: do not touch them just to ask)
        if (singBoxUsed && (commandServer != null || Xraywrap.running())) Thread { runCatching { cleanup() } }.start()
        worker.shutdown()
        super.onDestroy()
    }

    // ── notification ────────────────────────────────────────────────────────
    @Volatile private var speedText: String? = null
    @Volatile private var lastSpeedAt = 0L

    private fun ensureChannel() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val nm = getSystemService(NotificationManager::class.java)
        // Creating it again only refreshes the name and description (the user's own channel choices stay).
        val ch = NotificationChannel(CHANNEL, getString(R.string.notif_channel, getString(R.string.app_name)), NotificationManager.IMPORTANCE_LOW)
        ch.description = getString(R.string.notif_channel_desc, getString(R.string.app_name))
        nm.createNotificationChannel(ch)
    }

    /**
     * The notification of the running tunnel. Title = the brand name; text = "Connected · server" (never an IP
     * address, link or key: [NotificationText]); the connected time is the system chronometer (the system draws it,
     * no updates from us); optional live speeds in the sub text only when the user turned them on.
     */
    private fun buildNotification(connected: Boolean): Notification {
        ensureChannel()
        val flags = PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        val open = PendingIntent.getActivity(this, 0, Intent(this, MainActivity::class.java), flags)
        val stop = PendingIntent.getService(this, 1, Intent(this, TunnelService::class.java).setAction(Actions.of(this, "STOP")), flags)
        val repost = PendingIntent.getService(this, 2, Intent(this, TunnelService::class.java).setAction(Actions.of(this, "REPOST")), flags)
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) Notification.Builder(this, CHANNEL) else
            @Suppress("DEPRECATION") Notification.Builder(this)
        builder
            .setSmallIcon(R.drawable.ic_stat_brand)
            .setColor(getColor(R.color.brand_notification))
            .setContentTitle(getString(R.string.app_name))
            .setContentText(
                if (connected) NotificationText.connectedLine(getString(R.string.tile_connected), profileName)
                else getString(R.string.notif_connecting),
            )
            .setCategory(Notification.CATEGORY_SERVICE)
            .setOngoing(true)
            .setContentIntent(open)
            .setDeleteIntent(repost)
            .addAction(Notification.Action.Builder(null, getString(R.string.notif_disconnect), stop).build())
        if (connected) {
            builder.setShowWhen(true).setWhen(Tunnel.snapshot.connectedAt ?: System.currentTimeMillis()).setUsesChronometer(true)
        } else {
            builder.setShowWhen(false)
        }
        if (connected) speedText?.let { builder.setSubText(it) }
        return builder.build()
    }

    private fun showNotification(connected: Boolean) {
        if (!connected) speedText = null
        val n = buildNotification(connected)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            startForeground(NOTIFICATION_ID, n, ServiceInfo.FOREGROUND_SERVICE_TYPE_SYSTEM_EXEMPTED)
        } else {
            startForeground(NOTIFICATION_ID, n)
        }
    }

    /**
     * Live speeds: only when the user turned them on, at most once every [NotificationText.SPEED_MIN_INTERVAL_MS],
     * and only when the text really changed. When they are off this does nothing (one cheap check).
     */
    private fun onSnapshot(snap: Tunnel.Snapshot) {
        if (snap.state != Tunnel.State.CONNECTED) return
        val on = Surfaces.speeds(this)
        if (!on) {
            if (speedText != null) {
                speedText = null
                notifyConnected()
            }
            return
        }
        val now = android.os.SystemClock.elapsedRealtime()
        if (now - lastSpeedAt < NotificationText.SPEED_MIN_INTERVAL_MS) return
        val text = if (snap.trafficAvailable) NotificationText.speedLine(snap.uplink, snap.downlink) else null
        if (text == speedText) return
        lastSpeedAt = now
        speedText = text
        notifyConnected()
    }

    private fun notifyConnected() {
        runCatching {
            getSystemService(NotificationManager::class.java).notify(NOTIFICATION_ID, buildNotification(connected = true))
        }
    }

    private fun stopForegroundCompat() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) stopForeground(STOP_FOREGROUND_REMOVE) else
            @Suppress("DEPRECATION") stopForeground(true)
    }

    // ── PlatformInterface ───────────────────────────────────────────────────
    override fun usePlatformAutoDetectInterfaceControl(): Boolean = true

    override fun autoDetectInterfaceControl(fd: Int) {
        protect(fd)
    }

    override fun openTun(options: TunOptions): Int {
        if (prepare(this) != null) error("android: missing vpn permission")
        val builder = Builder().setSession(profileName.ifBlank { getString(R.string.app_name) }).setMtu(options.mtu)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) builder.setMetered(false)

        // Per-app split tunnel ("only these apps" / "all but these apps"), straight from the config.
        val include = options.includePackage
        if (include.hasNext()) {
            while (include.hasNext()) {
                val p = include.next()
                runCatching { builder.addAllowedApplication(p) } // an app that is not installed is skipped
            }
        } else {
            val exclude = options.excludePackage
            while (exclude.hasNext()) {
                val p = exclude.next()
                runCatching { builder.addDisallowedApplication(p) }
            }
        }

        val v4 = options.inet4Address
        while (v4.hasNext()) v4.next().let { builder.addAddress(it.address(), it.prefix()) }
        val v6 = options.inet6Address
        while (v6.hasNext()) v6.next().let { builder.addAddress(it.address(), it.prefix()) }

        if (options.autoRoute) {
            if (options.dnsMode.value != Libbox.DNSModeDisabled) {
                val dns = options.dnsServerAddress
                while (dns.hasNext()) builder.addDnsServer(dns.next())
            }
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                val r4 = options.inet4RouteAddress
                if (r4.hasNext()) while (r4.hasNext()) builder.addRoute(r4.next().toIpPrefix())
                else if (options.inet4Address.hasNext()) builder.addRoute("0.0.0.0", 0)
                val r6 = options.inet6RouteAddress
                if (r6.hasNext()) while (r6.hasNext()) builder.addRoute(r6.next().toIpPrefix())
                else if (options.inet6Address.hasNext()) builder.addRoute("::", 0)
                val e4 = options.inet4RouteExcludeAddress
                while (e4.hasNext()) builder.excludeRoute(e4.next().toIpPrefix())
                val e6 = options.inet6RouteExcludeAddress
                while (e6.hasNext()) builder.excludeRoute(e6.next().toIpPrefix())
            } else {
                val r4 = options.inet4RouteRange
                while (r4.hasNext()) r4.next().let { builder.addRoute(it.address(), it.prefix()) }
                val r6 = options.inet6RouteRange
                while (r6.hasNext()) r6.next().let { builder.addRoute(it.address(), it.prefix()) }
            }
        }
        tunFd?.let { runCatching { it.close() } }
        tunFd = null
        val pfd = builder.establish() ?: error("android: the application is not prepared or is revoked")
        tunFd = pfd
        return pfd.fd
    }

    private fun RoutePrefix.toIpPrefix(): IpPrefix =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) IpPrefix(InetAddress.getByName(address()), prefix())
        else error("IpPrefix needs API 33")

    override fun localDNSTransport(): LocalDNSTransport = LocalResolver

    override fun findConnectionOwner(
        ipProtocol: Int, sourceAddress: String, sourcePort: Int, destinationAddress: String, destinationPort: Int,
    ): ConnectionOwner = error("not supported")

    override fun startDefaultInterfaceMonitor(listener: InterfaceUpdateListener) = NetworkMonitor.setListener(listener)

    override fun closeDefaultInterfaceMonitor(listener: InterfaceUpdateListener) = NetworkMonitor.setListener(null)

    override fun getInterfaces(): NetworkInterfaceIterator = Core.interfaces(this)

    override fun underNetworkExtension(): Boolean = false
    override fun includeAllNetworks(): Boolean = false
    override fun readWIFIState(): WIFIState? = null // no Wi-Fi based rules: no location permission needed
    override fun clearDNSCache() {}
    override fun sendNotification(notification: BoxNotification) {}
    override fun cancelNotification(identifier: String, typeID: Int) {}
    override fun startNeighborMonitor(listener: NeighborUpdateListener?) {}
    override fun closeNeighborMonitor(listener: NeighborUpdateListener?) {}
    override fun registerMyInterface(name: String?) {}
    override fun usePlatformShell(): Boolean = false
    override fun checkPlatformShell() = error("not supported")
    override fun openShellSession(
        user: PlatformUser?, command: String?, environ: StringIterator?, term: String?, rows: Int, cols: Int,
    ): ShellSession = error("not supported")
    override fun lookupUser(username: String?): PlatformUser = error("not supported")
    override fun lookupSFTPServer(): String = error("not supported")
    override fun readSystemSSHHostKey(): String = error("not supported")
    override fun tailscaleHostname(): String = "${Build.MANUFACTURER} ${Build.MODEL}"
    override fun usePlatformBridge(): Boolean = false
    override fun createBridge(options: BridgeOptions?): BridgeSession = error("not supported")

    // ── CommandServerHandler ────────────────────────────────────────────────
    override fun serviceStop() = stopTunnel(null)
    override fun serviceReload() {}
    override fun getSystemProxyStatus(): SystemProxyStatus = SystemProxyStatus()
    override fun setSystemProxyEnabled(isEnabled: Boolean) {}
    override fun triggerNativeCrash() {}
    override fun writeDebugMessage(message: String?) {
        Log.d("sing-box", message ?: "")
    }
    override fun connectSSHAgent(): Int = -1
}
