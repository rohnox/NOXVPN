package app.vpnclient.core

/**
 * What the native OpenVPN 3 core calls back into (tun builder, socket protection, events, log). All calls come
 * from the thread that runs [OpenVpnNative.nativeConnect]. Written for this app; the method set follows the
 * core's public TunBuilderBase / ClientAPI contract (client/ovpncli.hpp), not any other app's code.
 */
interface OpenVpnHost {
    /** A new tunnel is about to be described. */
    fun tunNew(): Boolean

    fun tunRemoteAddress(address: String, ipv6: Boolean): Boolean

    fun tunAddress(address: String, prefix: Int, ipv6: Boolean): Boolean

    /** Send all traffic of the address families into the tunnel (redirect-gateway). */
    fun tunRerouteGateway(ipv4: Boolean, ipv6: Boolean): Boolean

    /** Include or (when [exclude]) exclude a route. */
    fun tunRoute(address: String, prefix: Int, ipv6: Boolean, exclude: Boolean): Boolean

    fun tunDns(address: String): Boolean

    fun tunSearchDomain(domain: String): Boolean

    fun tunMtu(mtu: Int): Boolean

    fun tunSessionName(name: String): Boolean

    /** [family] is 4 or 6. */
    fun tunAllowFamily(family: Int, allow: Boolean): Boolean

    /** Creates the TUN device; returns its file descriptor (ownership passes to the core) or -1. */
    fun tunEstablish(): Int

    fun tunTeardown(disconnect: Boolean)

    /** VpnService.protect(fd): keeps the control socket out of the tunnel. */
    fun protectSocket(fd: Int): Boolean

    fun onEvent(name: String, info: String, error: Boolean, fatal: Boolean)

    fun onLog(text: String)
}
