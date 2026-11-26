package app.vpnclient.core

import android.annotation.SuppressLint
import android.app.PendingIntent
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.graphics.drawable.Icon
import android.os.Build
import android.service.quicksettings.Tile
import android.service.quicksettings.TileService
import app.vpnclient.MainActivity
import app.vpnclient.R

/**
 * Quick Settings tile: label = the brand short name, a monochrome brand icon, active while connected. A tap
 * connects (with the last connection) or disconnects; a long press opens the app (the system sends
 * QS_TILE_PREFERENCES to [MainActivity]). When there is no last connection, the VPN permission is missing or the
 * subscription ended, a tap opens the app instead of pretending.
 */
class QuickTile : TileService() {
    companion object {
        /** Asks Android to redraw the tile (called on every real state change). */
        fun refresh(context: Context) {
            runCatching { requestListeningState(context, ComponentName(context, QuickTile::class.java)) }
        }
    }

    override fun onStartListening() = render()

    override fun onClick() {
        Tunnel.appContext = applicationContext
        if (QuickToggle.toggle(this) == QuickToggle.Result.NEEDS_APP) openApp()
        render()
    }

    @SuppressLint("StartActivityAndCollapseDeprecated")
    private fun openApp() {
        val intent = Intent(this, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        if (Build.VERSION.SDK_INT >= 34) {
            startActivityAndCollapse(
                PendingIntent.getActivity(this, 0, intent, PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT),
            )
        } else {
            @Suppress("DEPRECATION")
            startActivityAndCollapse(intent)
        }
    }

    private fun render() {
        val tile = qsTile ?: return
        val s = Tunnel.snapshot
        tile.state = when (s.state) {
            Tunnel.State.CONNECTED -> Tile.STATE_ACTIVE
            else -> Tile.STATE_INACTIVE
        }
        tile.label = getString(R.string.app_short_name)
        tile.icon = Icon.createWithResource(this, R.drawable.ic_tile_brand)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            tile.subtitle = when (s.state) {
                Tunnel.State.CONNECTED -> NotificationText.safeServerName(s.profileName) ?: getString(R.string.tile_connected)
                Tunnel.State.CONNECTING -> getString(R.string.notif_connecting)
                Tunnel.State.FAILED -> getString(R.string.tile_failed)
                else -> getString(R.string.tile_disconnected)
            }
        }
        tile.updateTile()
    }
}
