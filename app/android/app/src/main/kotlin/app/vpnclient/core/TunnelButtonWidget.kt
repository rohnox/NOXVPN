package app.vpnclient.core

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews
import app.vpnclient.R

/**
 * The small home-screen widget: one round connect button that shows the state by colour AND icon
 * (off / busy / connected / failed). A tap toggles; with no saved server, no VPN permission or an ended
 * subscription it opens the app instead. Drawn only on a real state change (no timer, no polling).
 */
class TunnelButtonWidget : AppWidgetProvider() {
    companion object {
        fun refresh(context: Context) {
            val mgr = AppWidgetManager.getInstance(context)
            val ids = runCatching { mgr.getAppWidgetIds(ComponentName(context, TunnelButtonWidget::class.java)) }.getOrNull()
            if (ids == null || ids.isEmpty()) return
            mgr.updateAppWidget(ids, views(context))
        }

        private fun views(context: Context): RemoteViews {
            val state = Surfaces.state()
            val v = RemoteViews(context.packageName, R.layout.widget_button)
            v.setImageViewResource(R.id.widget_button, WidgetViews.buttonRes(WidgetModel.look(state)))
            WidgetViews.setDescription(v, R.id.widget_button, WidgetViews.buttonDescription(context, state))
            v.setOnClickPendingIntent(R.id.widget_button, WidgetViews.togglePending(context, TunnelButtonWidget::class.java, 2))
            return v
        }
    }

    override fun onUpdate(context: Context, mgr: AppWidgetManager, ids: IntArray) {
        Tunnel.appContext = context.applicationContext
        mgr.updateAppWidget(ids, views(context))
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        if (intent.action != Actions.of(context, "WIDGET_TOGGLE")) return
        WidgetViews.onToggle(context)
    }
}
