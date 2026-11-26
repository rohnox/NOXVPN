package app.vpnclient.core

import android.util.Log
import io.nekohasekai.libbox.CommandClient
import io.nekohasekai.libbox.CommandClientHandler
import io.nekohasekai.libbox.CommandClientOptions
import io.nekohasekai.libbox.ConnectionEvents
import io.nekohasekai.libbox.Libbox
import io.nekohasekai.libbox.LogIterator
import io.nekohasekai.libbox.OutboundGroupItemIterator
import io.nekohasekai.libbox.OutboundGroupIterator
import io.nekohasekai.libbox.StatusMessage
import io.nekohasekai.libbox.StringIterator

/**
 * How often the core's traffic counters are read. One stream from the core (never a poll loop of
 * ours), at the pace the UI needs: 1 s while the numbers are on screen, slower otherwise, and
 * stopped while the app is in the background (the notification shows no numbers). The app tells
 * us through [StatsPolicy.set]; the counters are cumulative, so nothing is lost by pausing.
 */
object StatsPolicy {
    const val ON_SCREEN_MS = 1_000L

    /** 0 = stopped. What the app asked for. */
    @Volatile
    private var requestedMs: Long = ON_SCREEN_MS

    /**
     * 0 = none. While "live speeds in the notification" is on, the core keeps reporting at least this slowly even
     * in the background (a few seconds apart, never faster than the app itself asked for).
     */
    @Volatile
    var backgroundFloorMs: Long = 0L
        set(value) {
            field = value.coerceAtLeast(0)
            apply()
        }

    /** What is really used: the app's pace, but never slower than the floor and never stopped while a floor is set. */
    @Volatile
    var intervalMs: Long = ON_SCREEN_MS
        private set

    @Volatile
    var client: StatsConsumer? = null

    /** Called from the app; reconnects the running stream at the new pace (or stops it). */
    fun set(ms: Long) {
        requestedMs = if (ms <= 0) 0L else ms.coerceIn(ON_SCREEN_MS, 60_000L)
        apply()
    }

    private fun apply() {
        val floor = backgroundFloorMs
        val next = when {
            floor <= 0 -> requestedMs
            requestedMs <= 0 -> floor
            else -> minOf(requestedMs, floor)
        }
        if (next == intervalMs) return
        intervalMs = next
        client?.restart(next)
    }
}

/** Whatever reads the running core's traffic counters at the pace [StatsPolicy] gives. */
interface StatsConsumer {
    fun restart(intervalMs: Long)
}

/** Reads the core's own traffic counters (real numbers only). */
class StatusClient : CommandClientHandler, StatsConsumer {
    private var client: CommandClient? = null

    @Synchronized
    fun connect(intervalMs: Long = StatsPolicy.intervalMs) {
        disconnectLocked()
        if (intervalMs <= 0) return
        val options = CommandClientOptions()
        options.addCommand(Libbox.CommandStatus)
        options.statusInterval = intervalMs * 1_000_000L // nanoseconds
        val c = CommandClient(this, options)
        try {
            c.connect()
            client = c
        } catch (e: Exception) {
            Log.w("StatusClient", "connect failed: ${e.message}")
        }
    }

    @Synchronized
    override fun restart(intervalMs: Long) = connect(intervalMs)

    @Synchronized
    fun disconnect() = disconnectLocked()

    private fun disconnectLocked() {
        runCatching { client?.disconnect() }
        client = null
    }

    override fun writeStatus(message: StatusMessage?) {
        val m = message ?: return
        Tunnel.update {
            if (it.state != Tunnel.State.CONNECTED) it else it.copy(
                trafficAvailable = m.trafficAvailable,
                uplink = m.uplink,
                downlink = m.downlink,
                uplinkTotal = m.uplinkTotal,
                downlinkTotal = m.downlinkTotal,
            )
        }
    }

    override fun connected() {}
    override fun disconnected(message: String?) {}
    override fun setDefaultLogLevel(level: Int) {}
    override fun clearLogs() {}
    override fun writeLogs(messageList: LogIterator?) {}
    override fun writeGroups(message: OutboundGroupIterator?) {}
    override fun writeOutbounds(message: OutboundGroupItemIterator?) {}
    override fun initializeClashMode(modeList: StringIterator?, currentMode: String?) {}
    override fun updateClashMode(newMode: String?) {}
    override fun writeConnectionEvents(events: ConnectionEvents?) {}
}
