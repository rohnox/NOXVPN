package app.vpnclient.core

import android.content.Context
import android.os.Handler
import android.os.Looper

/**
 * Single source of truth for the tunnel state on the Android side.
 * Only real events from [TunnelService] change it; Flutter just listens.
 */
object Tunnel {
    enum class State { DISCONNECTED, CONNECTING, CONNECTED, DISCONNECTING, FAILED }

    data class Snapshot(
        val state: State,
        val error: String? = null,
        val profileName: String? = null,
        val connectedAt: Long? = null,
        val uplinkTotal: Long = 0,
        val downlinkTotal: Long = 0,
        val uplink: Long = 0,
        val downlink: Long = 0,
        val trafficAvailable: Boolean = false,
        /** Which engine runs the tunnel: "sing-box" (default) or "openvpn3". */
        val engine: String = "sing-box",
        /** The engine's own failure label (OpenVPN 3 event / status name, e.g. AUTH_FAILED); null for sing-box. */
        val errorCode: String? = null,
        /** False when the OpenVPN server routes only some networks through the tunnel (split tunnel). */
        val fullTunnel: Boolean = true,
    ) {
        fun toMap(): Map<String, Any?> = mapOf(
            "state" to state.name.lowercase(),
            "engine" to engine,
            "errorCode" to errorCode,
            "fullTunnel" to fullTunnel,
            "error" to error,
            "profileName" to profileName,
            "connectedAt" to connectedAt,
            "uplinkTotal" to uplinkTotal,
            "downlinkTotal" to downlinkTotal,
            "uplink" to uplink,
            "downlink" to downlink,
            "trafficAvailable" to trafficAvailable,
        )
    }

    private val main = Handler(Looper.getMainLooper())

    @Volatile
    var snapshot = Snapshot(State.DISCONNECTED)
        private set

    /** Receives every change on the main thread (set by MainActivity's EventChannel). */
    var listener: ((Snapshot) -> Unit)? = null
        set(value) {
            field = value
            value?.let { l -> main.post { l(snapshot) } }
        }

    /** Set by [TunnelService] while it runs: called on every snapshot (traffic numbers included). */
    @Volatile
    var notificationHook: ((Snapshot) -> Unit)? = null

    /** Set by the service and the activity, so the Quick Settings tile can be told to redraw. */
    @Volatile
    var appContext: Context? = null

    @Synchronized
    fun update(transform: (Snapshot) -> Snapshot) {
        val before = snapshot.state
        snapshot = transform(snapshot)
        val s = snapshot
        main.post { listener?.invoke(s) }
        // The service redraws its notification (the live speeds, when the user turned them on).
        notificationHook?.invoke(s)
        if (s.state != before) {
            // tile, both widgets and the launcher shortcut: redrawn on a real state change only, never on a timer
            appContext?.let { ctx -> main.post { runCatching { Surfaces.refreshAll(ctx) } } }
        }
    }

    fun set(state: State, error: String? = null, errorCode: String? = null) = update {
        when (state) {
            State.CONNECTED -> it.copy(state = state, error = null, errorCode = null, connectedAt = it.connectedAt ?: System.currentTimeMillis())
            State.DISCONNECTED -> Snapshot(State.DISCONNECTED, profileName = it.profileName, engine = it.engine)
            State.FAILED -> Snapshot(State.FAILED, error = error, profileName = it.profileName, engine = it.engine, errorCode = errorCode)
            else -> it.copy(state = state, error = null, errorCode = null)
        }
    }
}
