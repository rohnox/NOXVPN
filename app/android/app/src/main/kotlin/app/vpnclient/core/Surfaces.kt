package app.vpnclient.core

import android.content.Context
import android.content.Intent
import android.content.pm.ShortcutInfo
import android.content.pm.ShortcutManager
import android.graphics.drawable.Icon
import android.net.VpnService
import android.os.Build
import app.vpnclient.MainActivity
import app.vpnclient.R
import org.json.JSONObject

/**
 * Everything outside the app that shows the connection: the two home-screen widgets, the Quick Settings tile
 * and the launcher shortcuts. They are redrawn ONLY when the tunnel state changes or the app pushes new
 * usage numbers: no timer, no polling, no wake-ups ([updatePeriodMillis] is 0 on both widgets).
 */
object Surfaces {
    private const val PREFS = "surfaces"
    private const val KEY_INFO = "widget_info"
    private const val KEY_SPEEDS = "notif_speeds"

    // ── numbers pushed by the app (from the subscription), kept for widgets after the app is gone ──────────────
    fun saveInfo(context: Context, json: String?) {
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit().apply {
            if (json.isNullOrBlank()) remove(KEY_INFO) else putString(KEY_INFO, json)
        }.apply()
    }

    fun info(context: Context): WidgetModel.Info? {
        val raw = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).getString(KEY_INFO, null) ?: return null
        return runCatching {
            val o = JSONObject(raw)
            WidgetModel.Info(
                expireAtMs = o.optLong("expireAtMs", 0),
                unlimitedTime = o.optBoolean("unlimitedTime", false),
                remainingBytes = o.optLong("remainingBytes", -1),
                unlimitedData = o.optBoolean("unlimitedData", false),
            )
        }.getOrNull()
    }

    // ── "show live speeds in the notification" (off by default; set from the app, read by the service) ──────────
    fun setSpeeds(context: Context, on: Boolean) {
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit().putBoolean(KEY_SPEEDS, on).apply()
        // while it is on the core must keep reporting traffic in the background, at a slow pace
        StatsPolicy.backgroundFloorMs = if (on) NotificationText.SPEED_MIN_INTERVAL_MS else 0L
    }

    fun speeds(context: Context): Boolean =
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).getBoolean(KEY_SPEEDS, false)

    // ── state shared by the widgets, the tile and the shortcut ────────────────────────────────────────────────
    fun state(): WidgetModel.State = when (Tunnel.snapshot.state) {
        Tunnel.State.DISCONNECTED -> WidgetModel.State.DISCONNECTED
        Tunnel.State.CONNECTING -> WidgetModel.State.CONNECTING
        Tunnel.State.CONNECTED -> WidgetModel.State.CONNECTED
        Tunnel.State.DISCONNECTING -> WidgetModel.State.DISCONNECTING
        Tunnel.State.FAILED -> WidgetModel.State.FAILED
    }

    /** The last saved connection, or null (a new install, or never connected). */
    fun savedName(context: Context): String? = runCatching { SavedProfile.load(context)?.name }.getOrNull()

    fun hasSavedProfile(context: Context): Boolean = runCatching { SavedProfile.load(context) != null }.getOrDefault(false)

    fun permissionGranted(context: Context): Boolean = VpnService.prepare(context) == null

    fun tap(context: Context): WidgetModel.Tap = WidgetModel.tap(
        state(),
        hasSavedProfile(context),
        permissionGranted(context),
        WidgetModel.expired(info(context), System.currentTimeMillis()),
    )

    /** Redraws everything that shows the state. Cheap, and only called when something really changed. */
    fun refreshAll(context: Context) {
        val app = context.applicationContext
        QuickTile.refresh(app)
        runCatching { TunnelWidget.refresh(app) }
        runCatching { TunnelButtonWidget.refresh(app) }
        runCatching { publishShortcuts(app) }
    }

    // ── launcher shortcuts (long-press on the app icon) ────────────────────────────────────────────────────────
    fun toggleShortcut(context: Context): ShortcutInfo {
        val label = context.getString(
            if (state() == WidgetModel.State.CONNECTED || state() == WidgetModel.State.CONNECTING) R.string.shortcut_disconnect
            else R.string.shortcut_connect,
        )
        return ShortcutInfo.Builder(context, "toggle")
            .setShortLabel(label)
            .setLongLabel(label)
            .setIcon(Icon.createWithResource(context, R.drawable.ic_shortcut_toggle))
            .setIntent(Intent(context, MainActivity::class.java).setAction(Actions.of(context, "TOGGLE")))
            .setRank(0)
            .build()
    }

    fun serversShortcut(context: Context): ShortcutInfo = ShortcutInfo.Builder(context, "servers")
        .setShortLabel(context.getString(R.string.shortcut_servers))
        .setLongLabel(context.getString(R.string.shortcut_servers))
        .setIcon(Icon.createWithResource(context, R.drawable.ic_shortcut_servers))
        .setIntent(Intent(context, MainActivity::class.java).setAction(Actions.of(context, "SERVERS")))
        .setRank(1)
        .build()

    fun publishShortcuts(context: Context) {
        if (Build.VERSION.SDK_INT < 25) return
        context.getSystemService(ShortcutManager::class.java).dynamicShortcuts =
            listOf(toggleShortcut(context), serversShortcut(context))
    }
}
