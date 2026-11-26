package app.vpnclient.core

import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews
import app.vpnclient.MainActivity
import app.vpnclient.R

/** The pieces both home-screen widgets share: the round connect button, the state line, the usage line. */
internal object WidgetViews {
    /** Round connect button for a look: colour AND icon change (so it is readable without colour vision). */
    fun buttonRes(look: WidgetModel.Look): Int = when (look) {
        WidgetModel.Look.IDLE -> R.drawable.widget_btn_idle
        WidgetModel.Look.CONNECTING -> R.drawable.widget_btn_connecting
        WidgetModel.Look.CONNECTED -> R.drawable.widget_btn_connected
        WidgetModel.Look.FAILED -> R.drawable.widget_btn_failed
    }

    fun buttonDescription(context: Context, state: WidgetModel.State): String = context.getString(
        when (state) {
            WidgetModel.State.CONNECTED, WidgetModel.State.CONNECTING -> R.string.notif_disconnect
            WidgetModel.State.DISCONNECTING -> R.string.widget_wait
            else -> R.string.widget_connect
        },
    )

    /** What the widget says about the connection. Never an IP address; an honest empty state without a server. */
    fun stateLine(context: Context, state: WidgetModel.State, serverName: String?, savedName: String?, hasSaved: Boolean): String =
        when (state) {
            WidgetModel.State.CONNECTED -> NotificationText.connectedLine(context.getString(R.string.tile_connected), serverName)
            WidgetModel.State.CONNECTING -> context.getString(R.string.notif_connecting)
            WidgetModel.State.DISCONNECTING -> context.getString(R.string.widget_disconnecting)
            WidgetModel.State.FAILED -> context.getString(R.string.tile_failed)
            WidgetModel.State.DISCONNECTED ->
                if (!hasSaved) context.getString(R.string.widget_empty)
                else NotificationText.safeServerName(savedName)
                    ?.let { context.getString(R.string.widget_off) + " · " + it }
                    ?: context.getString(R.string.widget_off)
        }

    /** "12 d · 8.5 GB", "∞ Unlimited", "Subscription ended", or null when the app never pushed any figure. */
    fun usageLine(context: Context, info: WidgetModel.Info?, nowMs: Long): String? {
        if (WidgetModel.expired(info, nowMs)) return context.getString(R.string.widget_expired)
        val u = WidgetModel.usage(info, nowMs) ?: return null
        if (u.daysUnlimited && u.dataUnlimited) return "∞ " + context.getString(R.string.widget_unlimited)
        val parts = mutableListOf<String>()
        if (u.daysUnlimited) parts += "∞" else u.days?.let { parts += context.getString(R.string.widget_unit_days, it) }
        if (u.dataUnlimited) parts += "∞" else u.bytes?.let { parts += WidgetModel.formatBytes(it) }
        return parts.takeIf { it.isNotEmpty() }?.joinToString(" · ")
    }

    /** Tap on the button: a broadcast to the widget's own provider (the receiver decides: toggle, or open the app). */
    fun togglePending(context: Context, provider: Class<*>, requestCode: Int): PendingIntent {
        val toggle = Intent(context, provider).setAction(Actions.of(context, "WIDGET_TOGGLE"))
        return PendingIntent.getBroadcast(context, requestCode, toggle, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
    }

    fun openAppPending(context: Context, requestCode: Int): PendingIntent = PendingIntent.getActivity(
        context, requestCode, Intent(context, MainActivity::class.java), PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
    )

    fun setDescription(v: RemoteViews, id: Int, text: CharSequence) = v.setCharSequence(id, "setContentDescription", text)

    /** What a tap on the button does (shared by both widgets). */
    fun onToggle(context: Context) {
        Tunnel.appContext = context.applicationContext
        when (Surfaces.tap(context)) {
            WidgetModel.Tap.WAIT -> {}
            WidgetModel.Tap.OPEN_APP ->
                context.startActivity(Intent(context, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
            WidgetModel.Tap.TOGGLE -> QuickToggle.toggle(context)
        }
        Surfaces.refreshAll(context)
    }
}
