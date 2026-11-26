package app.vpnclient.core

import android.content.Context
import android.net.VpnService

/**
 * One connect / disconnect action shared by the Quick Settings tile, the home-screen widget,
 * the launcher shortcut and auto-connect on boot. It uses the last connection (SavedProfile);
 * without one, or without the VPN permission, it reports that the app must be opened.
 */
object QuickToggle {
    enum class Result { CONNECTING, DISCONNECTING, NEEDS_APP, BUSY }

    fun canConnect(context: Context): Boolean =
        VpnService.prepare(context) == null && runCatching { SavedProfile.load(context) }.getOrNull() != null

    fun connect(context: Context): Result {
        val saved = runCatching { SavedProfile.load(context) }.getOrNull()
        if (saved == null || VpnService.prepare(context) != null) return Result.NEEDS_APP
        // a finished subscription: the app opens and explains (it also refreshes the numbers when it opens)
        if (WidgetModel.expired(Surfaces.info(context), System.currentTimeMillis())) return Result.NEEDS_APP
        TunnelService.start(context.applicationContext, saved.config, saved.name, saved.xray, saved.engine)
        return Result.CONNECTING
    }

    fun toggle(context: Context): Result = when (Tunnel.snapshot.state) {
        Tunnel.State.CONNECTED, Tunnel.State.CONNECTING -> {
            TunnelService.stop(context.applicationContext)
            Result.DISCONNECTING
        }
        Tunnel.State.DISCONNECTING -> Result.BUSY
        else -> connect(context)
    }

    // ── "connect when the phone starts" (off by default; set from the app) ──────────────
    private const val PREFS = "quick"
    private const val KEY_BOOT = "connect_on_boot"

    fun setConnectOnBoot(context: Context, on: Boolean) =
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit().putBoolean(KEY_BOOT, on).apply()

    fun connectOnBoot(context: Context): Boolean =
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).getBoolean(KEY_BOOT, false)
}
