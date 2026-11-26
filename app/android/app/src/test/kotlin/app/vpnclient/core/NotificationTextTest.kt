package app.vpnclient.core

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class NotificationTextTest {
    private val ip4 = Regex("""\b\d{1,3}(\.\d{1,3}){3}\b""")

    @Test
    fun plainNamesStayAsTheyAre() {
        assertEquals("Connected · Germany 2", NotificationText.connectedLine("Connected", "Germany 2"))
        assertEquals("Connected · سرور آلمان", NotificationText.connectedLine("Connected", "سرور آلمان"))
    }

    @Test
    fun noNameMeansJustConnected() {
        assertEquals("Connected", NotificationText.connectedLine("Connected", null))
        assertEquals("Connected", NotificationText.connectedLine("Connected", ""))
        assertEquals("Connected", NotificationText.connectedLine("Connected", "   "))
    }

    @Test
    fun anAddressIsNeverShown() {
        val names = listOf(
            "1.2.3.4",
            "185.12.3.4:443",
            "Germany 185.12.3.4",
            "185.12.3.4 | Germany",
            "[2001:db8::1]:443",
            "2001:db8:0:0:0:0:0:1",
            "fe80::1",
            "NL 91.107.133.221:8443 fast",
        )
        for (n in names) {
            val line = NotificationText.connectedLine("Connected", n)
            assertFalse("IPv4 in <$line> for <$n>", ip4.containsMatchIn(line))
            assertFalse("IPv6 in <$line> for <$n>", line.contains("2001:") || line.contains("fe80"))
        }
        // an address-only name leaves only "Connected"
        assertEquals("Connected", NotificationText.connectedLine("Connected", "1.2.3.4"))
        assertEquals("Connected", NotificationText.connectedLine("Connected", "[2001:db8::1]:443"))
    }

    @Test
    fun aLinkOrKeyIsNeverShown() {
        val line = NotificationText.connectedLine("Connected", "vless://11111111-2222-3333-4444-555555555555@host:443?security=tls#x")
        assertFalse(line.contains("vless"))
        assertFalse(line.contains("5555"))
        assertEquals("Connected", line)
        assertNull(NotificationText.safeServerName("https://sub.example.com/token/abc"))
    }

    @Test
    fun longNamesAreCut() {
        val s = NotificationText.safeServerName("x".repeat(200))!!
        assertTrue(s.length <= 40)
        assertTrue(s.endsWith("…"))
    }

    @Test
    fun speedsAreReadable() {
        assertEquals("0 B/s", NotificationText.rate(0))
        assertEquals("0 B/s", NotificationText.rate(-5))
        assertEquals("1.0 KB/s", NotificationText.rate(1024))
        assertEquals("1.5 MB/s", NotificationText.rate(1_572_864))
        assertEquals("↑ 1.0 KB/s  ↓ 1.5 MB/s", NotificationText.speedLine(1024, 1_572_864))
    }

    @Test
    fun theSpeedsAreThrottled() {
        assertTrue(NotificationText.SPEED_MIN_INTERVAL_MS >= 3_000)
    }
}
