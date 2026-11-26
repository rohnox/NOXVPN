// Shared libbox setup and platform helpers (getInterfaces adapted from sing-box-for-android,
// GPL-3.0, (C) SagerNet).
package app.vpnclient.core

import android.content.Context
import android.net.ConnectivityManager
import android.net.NetworkCapabilities
import android.os.Build
import android.system.OsConstants
import io.nekohasekai.libbox.Libbox
import io.nekohasekai.libbox.NetworkInterfaceIterator
import io.nekohasekai.libbox.SetupOptions
import io.nekohasekai.libbox.StringIterator
import java.io.File
import java.net.Inet6Address
import java.net.InterfaceAddress
import java.net.NetworkInterface
import io.nekohasekai.libbox.NetworkInterface as BoxNetworkInterface

object Core {
    @Volatile
    private var ready = false

    /** Only one core instance at a time: the tunnel OR a probe. */
    val lock = Any()

    @Synchronized
    fun setup(context: Context) {
        if (ready) return
        val work = File(context.filesDir, "core").apply { mkdirs() }
        Libbox.setup(
            SetupOptions().also {
                it.basePath = context.filesDir.path
                it.workingPath = work.path
                it.tempPath = context.cacheDir.path
                // Go stack workaround used by sing-box-for-android (golang/go#68760)
                it.fixAndroidStack = Build.VERSION.SDK_INT in 24..25 || Build.VERSION.SDK_INT >= 28
                it.logMaxLines = 300
                it.debug = false
                it.crashReportSource = "Core"
            },
        )
        ready = true
    }

    fun interfaces(context: Context): NetworkInterfaceIterator {
        val cm = context.getSystemService(ConnectivityManager::class.java)
        val javaInterfaces = NetworkInterface.getNetworkInterfaces()?.toList().orEmpty()
        val result = mutableListOf<BoxNetworkInterface>()
        @Suppress("DEPRECATION")
        for (network in cm.allNetworks) {
            val lp = cm.getLinkProperties(network) ?: continue
            val caps = cm.getNetworkCapabilities(network) ?: continue
            val ni = javaInterfaces.find { it.name == lp.interfaceName } ?: continue
            val box = BoxNetworkInterface()
            box.name = lp.interfaceName
            box.index = ni.index
            runCatching { box.mtu = ni.mtu }
            box.dnsServer = StringArray(lp.dnsServers.mapNotNull { it.hostAddress }.iterator())
            box.gateway = StringArray(
                lp.routes.filter { it.destination.prefixLength == 0 }.mapNotNull { it.gateway }
                    .filterNot { it.isAnyLocalAddress }.mapNotNull { it.hostAddress }.iterator(),
            )
            box.type = when {
                caps.hasTransport(NetworkCapabilities.TRANSPORT_WIFI) -> Libbox.InterfaceTypeWIFI
                caps.hasTransport(NetworkCapabilities.TRANSPORT_CELLULAR) -> Libbox.InterfaceTypeCellular
                caps.hasTransport(NetworkCapabilities.TRANSPORT_ETHERNET) -> Libbox.InterfaceTypeEthernet
                else -> Libbox.InterfaceTypeOther
            }
            box.addresses = StringArray(ni.interfaceAddresses.map { it.toPrefix() }.iterator())
            var f = 0
            if (caps.hasCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET)) f = OsConstants.IFF_UP or OsConstants.IFF_RUNNING
            if (ni.isLoopback) f = f or OsConstants.IFF_LOOPBACK
            if (ni.isPointToPoint) f = f or OsConstants.IFF_POINTOPOINT
            if (ni.supportsMulticast()) f = f or OsConstants.IFF_MULTICAST
            box.flags = f
            box.metered = !caps.hasCapability(NetworkCapabilities.NET_CAPABILITY_NOT_METERED)
            result.add(box)
        }
        return InterfaceArray(result.iterator())
    }

    private fun InterfaceAddress.toPrefix(): String =
        if (address is Inet6Address) "${Inet6Address.getByAddress(address.address).hostAddress}/$networkPrefixLength"
        else "${address.hostAddress}/$networkPrefixLength"
}

class StringArray(private val it: Iterator<String>) : StringIterator {
    override fun len(): Int = 0
    override fun hasNext(): Boolean = it.hasNext()
    override fun next(): String = it.next()
}

class InterfaceArray(private val it: Iterator<BoxNetworkInterface>) : NetworkInterfaceIterator {
    override fun hasNext(): Boolean = it.hasNext()
    override fun next(): BoxNetworkInterface = it.next()
}
