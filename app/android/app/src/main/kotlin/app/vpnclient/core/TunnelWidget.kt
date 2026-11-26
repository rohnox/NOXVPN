package app.vpnclient.core

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.view.View
import android.widget.RemoteViews
import app.vpnclient.R

/**
 * The medium home-screen widget: brand short name, state, connected server, remaining usage (days and data, or ∞),
 * and the round connect button. Drawn only when the tunnel state / server changes or the app pushes new usage
 * numbers (no timer, no polling); [TunnelButtonWidget] is the small one.
 */
class TunnelWidget : AppWidgetProvider() {
    companion object {
        /** Redraws every widget of this kind (called on each real state change). */
        fun refresh(context: Context) {
            val mgr = AppWidgetManager.getInstance(context)
            val ids = runCatching { mgr.getAppWidgetIds(ComponentName(context, TunnelWidget::class.java)) }.getOrNull()
            if (ids == null || ids.isEmpty()) return
            mgr.updateAppWidget(ids, views(context))
        }

        private fun views(context: Context): RemoteViews {
            val snap = Tunnel.snapshot
            val state = Surfaces.state()
            val look = WidgetModel.look(state)
            val now = System.currentTimeMillis()
            val saved = if (state == WidgetModel.State.DISCONNECTED) Surfaces.savedName(context) else null
            val hasSaved = state != WidgetModel.State.DISCONNECTED || saved != null || Surfaces.hasSavedProfile(context)
            val v = RemoteViews(context.packageName, R.layout.widget_tunnel)
            v.setTextViewText(R.id.widget_title, context.getString(R.string.app_short_name))
            v.setTextViewText(R.id.widget_state, WidgetViews.stateLine(context, state, snap.profileName, saved, hasSaved))
            val usage = WidgetViews.usageLine(context, Surfaces.info(context), now)
            if (usage == null) {
                v.setViewVisibility(R.id.widget_usage, View.GONE)
            } else {
                v.setViewVisibility(R.id.widget_usage, View.VISIBLE)
                v.setTextViewText(R.id.widget_usage, usage)
            }
            v.setImageViewResource(R.id.widget_button, WidgetViews.buttonRes(look))
            WidgetViews.setDescription(v, R.id.widget_button, WidgetViews.buttonDescription(context, state))
            v.setOnClickPendingIntent(R.id.widget_button, WidgetViews.togglePending(context, TunnelWidget::class.java, 0))
            v.setOnClickPendingIntent(R.id.widget_root, WidgetViews.openAppPending(context, 1))
            return v
        }
    }

    override fun onUpdate(context: Context, mgr: AppWidgetManager, ids: IntArray) {
        // Also called by the system after a reboot or when the launcher restarts: the state shown is then the real
        // one (disconnected until a service is running again), never a remembered "connected".
        Tunnel.appContext = context.applicationContext
        mgr.updateAppWidget(ids, views(context))
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        if (intent.action != Actions.of(context, "WIDGET_TOGGLE")) return
        WidgetViews.onToggle(context)
    }
}
