package app.vpnclient.core

import android.util.Log

/**
 * The native OpenVPN 3 engine (libovpnengine.so, see app/android/app/src/main/cpp). Only present in builds made with the
 * OpenVPN engine switched on; otherwise [available] is false and nothing here is ever called.
 *
 * The method names and signatures are registered by the native library in JNI_OnLoad; a unit test
 * (test/unit/openvpn_native_contract_test.dart) checks that this file, [OpenVpnHost] and the C++ table agree.
 */
object OpenVpnNative {
    private const val TAG = "OpenVpnNative"

    /** True when the native library is in this build and loaded. */
    val available: Boolean by lazy {
        try {
            System.loadLibrary("ovpnengine")
            true
        } catch (e: Throwable) {
            Log.i(TAG, "OpenVPN 3 engine not included in this build: ${e.message}")
            false
        }
    }

    /** Core platform string and the OpenSSL version it is linked with. */
    @JvmStatic external fun nativeVersion(): String

    /** Crypto library self test ("" or a text; used by the Advanced screen only). */
    @JvmStatic external fun nativeSelfTest(): String

    /**
     * Parses a profile: [error "1"/"0", message, autologin "1"/"0", remote host, remote port, remote proto,
     * has CA "1"/"0"].
     */
    @JvmStatic external fun nativeEval(profile: String, options: Array<String>): Array<String>

    /**
     * Runs one session on the calling thread and returns when it ends: "" after a clean stop, otherwise
     * "status: message". [options] are "key=value" strings (see [OpenVpnEngine.options]).
     */
    @JvmStatic external fun nativeConnect(
        host: OpenVpnHost,
        profile: String,
        username: String,
        password: String,
        options: Array<String>,
    ): String

    @JvmStatic external fun nativeStop()
    @JvmStatic external fun nativePause(reason: String)
    @JvmStatic external fun nativeResume()
    @JvmStatic external fun nativeReconnect(seconds: Int)

    /** [tun bytes in (downloaded), tun bytes out (uploaded), transport bytes in, transport bytes out]. */
    @JvmStatic external fun nativeStats(): LongArray

    /** [server host, port, proto, server ip, vpn ip4, vpn ip6, mtu, tun name], empty before the session is up. */
    @JvmStatic external fun nativeConnectionInfo(): Array<String>
}
