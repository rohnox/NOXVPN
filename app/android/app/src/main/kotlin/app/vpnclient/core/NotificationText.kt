package app.vpnclient.core

import java.util.Locale

/**
 * The words of the VPN notification. Pure Kotlin (no Android classes) so the rules can be unit-tested on the JVM.
 *
 * Rules: the title is the brand name, the text is "Connected" plus the server name, and the notification NEVER
 * shows an IP address (a server is often named after its host), a subscription link or a key.
 */
object NotificationText {
    private val ipv4 = Regex("""\[?\b\d{1,3}(?:\.\d{1,3}){3}\b\]?(?::\d{1,5})?""")
    private val ipv6Full = Regex("""\[?(?:[0-9a-fA-F]{0,4}:){3,7}[0-9a-fA-F]{0,4}\]?(?::\d{1,5})?""")
    private val ipv6Short = Regex("""\[?\b[0-9a-fA-F]{1,4}::[0-9a-fA-F:]*\]?""")
    private val link = Regex("""(?i)\b[a-z][a-z0-9+.\-]*://\S+""")
    private const val MAX_SERVER = 40

    /** The server name without anything that looks like an address or a link; null when nothing is left. */
    fun safeServerName(name: String?): String? {
        if (name.isNullOrBlank()) return null
        var s: String = name
        for (re in listOf(link, ipv6Full, ipv6Short, ipv4)) s = re.replace(s, " ")
        s = s.replace(Regex("""\s+"""), " ").trim().trim('-', '|', '·', ':', ',', '/', ' ')
        if (s.isEmpty()) return null
        if (s.length > MAX_SERVER) s = s.take(MAX_SERVER - 1).trimEnd() + "…"
        return s
    }

    /** "Connected · Server name", or just "Connected" when the name is empty or was only an address. */
    fun connectedLine(connectedLabel: String, serverName: String?): String {
        val s = safeServerName(serverName) ?: return connectedLabel
        return "$connectedLabel · $s"
    }

    /** "↑ 1.2 MB/s  ↓ 3.4 MB/s" (bytes per second in, always Latin digits and units). */
    fun speedLine(uplink: Long, downlink: Long): String = "↑ ${rate(uplink)}  ↓ ${rate(downlink)}"

    fun rate(bytesPerSecond: Long): String {
        val b = bytesPerSecond.coerceAtLeast(0).toDouble()
        return when {
            b < 1024 -> String.format(Locale.ROOT, "%d B/s", b.toLong())
            b < 1024 * 1024 -> String.format(Locale.ROOT, "%.1f KB/s", b / 1024)
            b < 1024.0 * 1024 * 1024 -> String.format(Locale.ROOT, "%.1f MB/s", b / (1024 * 1024))
            else -> String.format(Locale.ROOT, "%.2f GB/s", b / (1024.0 * 1024 * 1024))
        }
    }

    /** How often the speeds may be redrawn at most (milliseconds): the notification must not wake the phone. */
    const val SPEED_MIN_INTERVAL_MS = 3_000L
}
