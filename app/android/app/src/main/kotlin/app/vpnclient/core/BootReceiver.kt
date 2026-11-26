package app.vpnclient.core

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/** "Connect when the phone starts": only if the user turned it on, with the last connection. */
class BootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != Intent.ACTION_BOOT_COMPLETED && intent.action != Intent.ACTION_MY_PACKAGE_REPLACED) return
        Tunnel.appContext = context.applicationContext
        // the open Wi-Fi watch does not survive a reboot / update: register it again
        if (OpenWifi.enabled(context)) OpenWifi.register(context)
        if (!QuickToggle.connectOnBoot(context)) return
        if (Tunnel.snapshot.state == Tunnel.State.DISCONNECTED) QuickToggle.connect(context)
    }
}
