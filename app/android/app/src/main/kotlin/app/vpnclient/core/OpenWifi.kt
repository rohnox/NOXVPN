package app.vpnclient.core

import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.net.ConnectivityManager
import android.net.Network
import android.net.NetworkCapabilities
import android.net.NetworkRequest
import android.net.wifi.WifiInfo
import android.os.Build
import android.util.Log

/**
 * "Connect on Wi-Fi without a password" (off by default, set from the app).
 *
 * A network callback with a PendingIntent: Android wakes [OpenWifiReceiver] whenever a Wi-Fi
 * network comes up, even with the app closed. Only the network's security type is read
 * (Android 12+), never its name or location, so no location permission is needed. The
 * registration does not survive a reboot or an app update, so [BootReceiver] and the app's
 * start register it again.
 */
object OpenWifi {
    private const val TAG = "OpenWifi"
    private const val PREFS = "quick"
    private const val KEY = "open_wifi"
    private const val REQUEST_CODE = 7

    fun enabled(context: Context): Boolean =
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).getBoolean(KEY, false)

    fun set(context: Context, on: Boolean) {
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit().putBoolean(KEY, on).apply()
        if (on) register(context) else unregister(context)
    }

    private fun pending(context: Context): PendingIntent {
        // The system adds the network to the intent, so it must be mutable on Android 12+.
        val mutable = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) PendingIntent.FLAG_MUTABLE else 0
        return PendingIntent.getBroadcast(
            context.applicationContext,
            REQUEST_CODE,
            Intent(context, OpenWifiReceiver::class.java).setAction(Actions.of(context, "OPEN_WIFI")),
            PendingIntent.FLAG_UPDATE_CURRENT or mutable,
        )
    }

    fun register(context: Context) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) return // security type needs Android 12
        val cm = context.getSystemService(ConnectivityManager::class.java) ?: return
        val request = NetworkRequest.Builder()
            .addTransportType(NetworkCapabilities.TRANSPORT_WIFI)
            .addCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET)
            .build()
        val pi = pending(context)
        runCatching { cm.unregisterNetworkCallback(pi) }
        runCatching { cm.registerNetworkCallback(request, pi) }.onFailure { Log.w(TAG, "register failed", it) }
    }

    fun unregister(context: Context) {
        val cm = context.getSystemService(ConnectivityManager::class.java) ?: return
        runCatching { cm.unregisterNetworkCallback(pending(context)) }
    }

    /** True only for a Wi-Fi network that has no password at all (open; not OWE "enhanced open"). */
    fun isOpen(context: Context, network: Network?): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S || network == null) return false
        val cm = context.getSystemService(ConnectivityManager::class.java) ?: return false
        val caps = cm.getNetworkCapabilities(network) ?: return false
        val info = caps.transportInfo as? WifiInfo ?: return false
        return info.currentSecurityType == WifiInfo.SECURITY_TYPE_OPEN
    }
}

class OpenWifiReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        Tunnel.appContext = context.applicationContext
        if (!OpenWifi.enabled(context)) return
        val network: Network? = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            intent.getParcelableExtra(ConnectivityManager.EXTRA_NETWORK, Network::class.java)
        } else {
            @Suppress("DEPRECATION") intent.getParcelableExtra(ConnectivityManager.EXTRA_NETWORK)
        }
        if (!OpenWifi.isOpen(context, network)) return
        val s = Tunnel.snapshot.state
        if (s == Tunnel.State.DISCONNECTED || s == Tunnel.State.FAILED) QuickToggle.connect(context)
    }
}
