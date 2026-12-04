package app.vpnclient.core

import android.content.Context
import android.os.Build
import android.util.Log
import io.nekohasekai.libbox.BridgeOptions
import io.nekohasekai.libbox.BridgeSession
import io.nekohasekai.libbox.CommandClient
import io.nekohasekai.libbox.CommandClientHandler
import io.nekohasekai.libbox.CommandClientOptions
import io.nekohasekai.libbox.CommandServer
import io.nekohasekai.libbox.CommandServerHandler
import io.nekohasekai.libbox.ConnectionEvents
import io.nekohasekai.libbox.ConnectionOwner
import io.nekohasekai.libbox.InterfaceUpdateListener
import io.nekohasekai.libbox.Libbox
import io.nekohasekai.libbox.LocalDNSTransport
import io.nekohasekai.libbox.LogIterator
import io.nekohasekai.libbox.NeighborUpdateListener
import io.nekohasekai.libbox.NetworkInterfaceIterator
import io.nekohasekai.libbox.OutboundGroupItemIterator
import io.nekohasekai.libbox.OutboundGroupIterator
import io.nekohasekai.libbox.OverrideOptions
import io.nekohasekai.libbox.PlatformInterface
import io.nekohasekai.libbox.PlatformUser
import io.nekohasekai.libbox.ShellSession
import io.nekohasekai.libbox.StatusMessage
import io.nekohasekai.libbox.StringIterator
import io.nekohasekai.libbox.SystemProxyStatus
import io.nekohasekai.libbox.TunOptions
import io.nekohasekai.libbox.WIFIState
import io.nekohasekai.xraywrap.Xraywrap
import java.util.concurrent.CountDownLatch
import java.util.concurrent.TimeUnit
import io.nekohasekai.libbox.Notification as BoxNotification

/**
 * Real delay test through each server with the core's own urltest.
 *  - tunnel connected: tests the "auto" group of the running core
 *  - tunnel off: starts the core briefly WITHOUT a tunnel ("test mode"), tests, stops it
 * Returns tag -> delay in ms (0 = no answer).
 */
object Probe {
    private const val TAG = "Probe"

    /** [xray]: Xray config for the servers that need it (local SOCKS bridges), or null. */
    fun run(context: Context, config: String?, xray: String?, groupTag: String, timeoutMs: Long): Map<String, Int> {
        if (Tunnel.snapshot.state == Tunnel.State.CONNECTED) return urlTest(groupTag, timeoutMs, freshCore = false)
        requireNotNull(config) { "probe config missing" }
        synchronized(Core.lock) {
            Core.setup(context)
            NetworkMonitor.start(context)
            val platform = ProbePlatform(context)
            val server = CommandServer(platform, platform)
            try {
                if (xray != null) {
                    Xraywrap.setProtector(null) // no tunnel of ours: nothing to protect from
                    Xraywrap.start(xray)
                }
                server.start()
                server.startOrReloadService(config, OverrideOptions())
                return urlTest(groupTag, timeoutMs, freshCore = true)
            } finally {
                runCatching { server.closeService() }
                runCatching { server.close() }
                if (xray != null) runCatching { Xraywrap.stop() }
                NetworkMonitor.stop()
            }
        }
    }

    /** Switches a selector group of the RUNNING core (e.g. "proxy" -> "s2" / "auto"). */
    fun select(groupTag: String, outboundTag: String) {
        check(Tunnel.snapshot.state == Tunnel.State.CONNECTED) { "tunnel not running" }
        val client = CommandClient(GroupHandler(groupTag), CommandClientOptions())
        client.connect()
        try {
            client.selectOutbound(groupTag, outboundTag)
        } finally {
            runCatching { client.disconnect() }
        }
    }

    /** The outbound a group of the RUNNING core uses now (e.g. "auto" -> "s1"), or null. */
    fun selected(groupTag: String, timeoutMs: Long = 4000): String? {
        if (Tunnel.snapshot.state != Tunnel.State.CONNECTED) return null
        val handler = GroupHandler(groupTag)
        val options = CommandClientOptions().apply { addCommand(Libbox.CommandGroup) }
        val client = CommandClient(handler, options)
        client.connect()
        try {
            handler.firstUpdate.await(timeoutMs, TimeUnit.MILLISECONDS)
            return handler.selected
        } finally {
            runCatching { client.disconnect() }
        }
    }

    private fun urlTest(groupTag: String, timeoutMs: Long, freshCore: Boolean): Map<String, Int> {
        val handler = GroupHandler(groupTag, freshCore = freshCore)
        val options = CommandClientOptions().apply { addCommand(Libbox.CommandGroup) }
        val client = CommandClient(handler, options)
        client.connect()
        try {
            handler.firstUpdate.await(5, TimeUnit.SECONDS)
            // In test mode (fresh core), sing-box may already have finished its initial URLTest
            // before firstUpdate arrived — return immediately instead of colliding on the 1s epoch.
            if (handler.allTested()) return handler.results()
            handler.armed = true
            runCatching { client.urlTest(groupTag) }
                .onFailure { Log.w(TAG, "urlTest($groupTag) failed: ${it.message}") }
            handler.done.await(timeoutMs, TimeUnit.MILLISECONDS)
            return handler.results()
        } finally {
            runCatching { client.disconnect() }
        }
    }

    private class GroupHandler(
        private val groupTag: String,
        private val freshCore: Boolean = false,
    ) : CommandClientHandler {
        val firstUpdate = CountDownLatch(1)
        val done = CountDownLatch(1)
        @Volatile var armed = false
        @Volatile var selected: String? = null
        private val initialTimes = HashMap<String, Long>()
        private val initialDelays = HashMap<String, Int>()
        private val latest = HashMap<String, Int>()
        private val tested = HashSet<String>()
        private var armedUpdates = 0

        @Synchronized
        fun allTested(): Boolean = latest.isNotEmpty() && tested.containsAll(latest.keys)

        @Synchronized
        fun results(): Map<String, Int> {
            // Fresh test-mode core: any positive delay came from this probe even if timestamp was in the same second.
            if (freshCore) {
                return latest.mapValues { (tag, delay) ->
                    if (tag in tested || delay > 0) delay else 0
                }
            }
            // Running core: if a group update arrived after urlTest() completed within the same 1s epoch,
            // accept positive delays from that post-arm update instead of falsely reporting 0.
            if (armedUpdates > 0 && tested.isEmpty()) {
                return latest.mapValues { (_, delay) -> if (delay > 0) delay else 0 }
            }
            return latest.filterKeys { it in tested }.toMap() +
                latest.keys.filter { it !in tested }.associateWith { 0 }
        }

        @Synchronized
        override fun writeGroups(message: OutboundGroupIterator?) {
            val groups = message ?: return
            var matched = false
            while (groups.hasNext()) {
                val g = groups.next()
                if (g.tag != groupTag) continue
                matched = true
                selected = g.selected?.takeIf { it.isNotEmpty() }
                val items = g.items
                while (items.hasNext()) {
                    val item = items.next()
                    val t = item.getURLTestTime()
                    val d = item.getURLTestDelay()
                    if (!armed) {
                        initialTimes[item.tag] = t
                        initialDelays[item.tag] = d
                        if (freshCore && t > 0 && d > 0) {
                            tested.add(item.tag)
                        }
                    } else {
                        val timeChanged = t != initialTimes[item.tag]
                        val delayChanged = d > 0 && d != initialDelays[item.tag]
                        if ((freshCore && (t > 0 || d > 0)) || timeChanged || delayChanged) {
                            tested.add(item.tag)
                        }
                    }
                    latest[item.tag] = d
                }
            }
            if (matched && armed) armedUpdates++
            firstUpdate.countDown()
            if (armed && allTested()) done.countDown()
        }

        override fun connected() {}
        override fun disconnected(message: String?) {
            Log.w(TAG, "client disconnected: $message")
            firstUpdate.countDown()
            done.countDown()
        }
        override fun setDefaultLogLevel(level: Int) {}
        override fun clearLogs() {}
        override fun writeLogs(messageList: LogIterator?) {}
        override fun writeStatus(message: StatusMessage?) {}
        override fun writeOutbounds(message: OutboundGroupItemIterator?) {}
        override fun initializeClashMode(modeList: StringIterator?, currentMode: String?) {}
        override fun updateClashMode(newMode: String?) {}
        override fun writeConnectionEvents(events: ConnectionEvents?) {}
    }
}

/** Minimal platform for test mode: no tunnel, real network monitor and DNS. */
private class ProbePlatform(private val context: Context) : PlatformInterface, CommandServerHandler {
    override fun usePlatformAutoDetectInterfaceControl(): Boolean = false
    override fun autoDetectInterfaceControl(fd: Int) {}
    override fun openTun(options: TunOptions): Int = error("test mode has no tunnel")
    override fun localDNSTransport(): LocalDNSTransport = LocalResolver
    override fun findConnectionOwner(
        ipProtocol: Int, sourceAddress: String, sourcePort: Int, destinationAddress: String, destinationPort: Int,
    ): ConnectionOwner = error("not supported")
    override fun startDefaultInterfaceMonitor(listener: InterfaceUpdateListener) = NetworkMonitor.setListener(listener)
    override fun closeDefaultInterfaceMonitor(listener: InterfaceUpdateListener) = NetworkMonitor.setListener(null)
    override fun getInterfaces(): NetworkInterfaceIterator = Core.interfaces(context)
    override fun underNetworkExtension(): Boolean = false
    override fun includeAllNetworks(): Boolean = false
    override fun readWIFIState(): WIFIState? = null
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

    override fun serviceStop() {}
    override fun serviceReload() {}
    override fun getSystemProxyStatus(): SystemProxyStatus = SystemProxyStatus()
    override fun setSystemProxyEnabled(isEnabled: Boolean) {}
    override fun triggerNativeCrash() {}
    override fun writeDebugMessage(message: String?) {}
    override fun connectSSHAgent(): Int = -1
}
