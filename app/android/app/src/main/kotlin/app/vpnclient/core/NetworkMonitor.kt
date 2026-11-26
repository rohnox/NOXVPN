// Adapted from sing-box-for-android (DefaultNetworkListener / DefaultNetworkMonitor),
// GPL-3.0, (C) SagerNet / Max Lv / Mygod Studio. Simplified for this app.
package app.vpnclient.core

import android.content.Context
import android.net.ConnectivityManager
import android.net.LinkProperties
import android.net.Network
import android.net.NetworkCapabilities
import android.net.NetworkRequest
import android.os.Build
import android.os.Handler
import android.os.HandlerThread
import io.nekohasekai.libbox.InterfaceUpdateListener
import java.net.NetworkInterface

/** Tracks the real (non-VPN) default network and reports it to the core. */
object NetworkMonitor {
    @Volatile
    var defaultNetwork: Network? = null
        private set

    private var listener: InterfaceUpdateListener? = null
    private lateinit var connectivity: ConnectivityManager
    private var registered = false
    private val handler by lazy { Handler(HandlerThread("network-monitor").apply { start() }.looper) }

    private val request = NetworkRequest.Builder()
        .addCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET)
        .addCapability(NetworkCapabilities.NET_CAPABILITY_NOT_RESTRICTED)
        .build()

    private val callback = object : ConnectivityManager.NetworkCallback() {
        override fun onAvailable(network: Network) {
            defaultNetwork = network
            notifyListener(network)
        }

        override fun onLinkPropertiesChanged(network: Network, linkProperties: LinkProperties) {
            if (network == defaultNetwork) notifyListener(network)
        }

        override fun onLost(network: Network) {
            if (network == defaultNetwork) {
                defaultNetwork = null
                notifyListener(null)
            }
        }
    }

    @Synchronized
    fun start(context: Context) {
        connectivity = context.getSystemService(ConnectivityManager::class.java)
        defaultNetwork = connectivity.activeNetwork
        if (registered) return
        // registerDefaultNetworkCallback would return our own VPN on Android 9+, so ask for
        // the best matching real network instead (needs CHANGE_NETWORK_STATE below API 31).
        when {
            Build.VERSION.SDK_INT >= 31 -> connectivity.registerBestMatchingNetworkCallback(request, callback, handler)
            Build.VERSION.SDK_INT >= 28 -> connectivity.requestNetwork(request, callback, handler)
            else -> connectivity.registerDefaultNetworkCallback(callback, handler)
        }
        registered = true
    }

    @Synchronized
    fun stop() {
        if (!registered) return
        runCatching { connectivity.unregisterNetworkCallback(callback) }
        registered = false
        listener = null
    }

    fun setListener(l: InterfaceUpdateListener?) {
        listener = l
        notifyListener(defaultNetwork)
    }

    private fun notifyListener(network: Network?) {
        val l = listener ?: return
        if (network == null) {
            l.updateDefaultInterface("", -1, false, false)
            return
        }
        repeat(10) {
            val lp = connectivity.getLinkProperties(network)
            val index = runCatching { NetworkInterface.getByName(lp?.interfaceName).index }.getOrNull()
            if (lp != null && index != null) {
                l.updateDefaultInterface(lp.interfaceName, index, false, false)
                return
            }
            Thread.sleep(100)
        }
    }
}
