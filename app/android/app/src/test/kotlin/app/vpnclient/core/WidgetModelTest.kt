package app.vpnclient.core

import app.vpnclient.core.WidgetModel.Look
import app.vpnclient.core.WidgetModel.State
import app.vpnclient.core.WidgetModel.Tap
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class WidgetModelTest {
    private val day = 86_400_000L
    private val now = 1_700_000_000_000L

    @Test
    fun everyStateHasItsOwnLook() {
        assertEquals(Look.IDLE, WidgetModel.look(State.DISCONNECTED))
        assertEquals(Look.CONNECTING, WidgetModel.look(State.CONNECTING))
        assertEquals(Look.CONNECTING, WidgetModel.look(State.DISCONNECTING))
        assertEquals(Look.CONNECTED, WidgetModel.look(State.CONNECTED))
        assertEquals(Look.FAILED, WidgetModel.look(State.FAILED))
        // four looks, four different buttons
        assertEquals(4, Look.values().toSet().size)
    }

    @Test
    fun tapConnectsOnlyWhenItReallyCan() {
        // everything in order: toggles
        assertEquals(Tap.TOGGLE, WidgetModel.tap(State.DISCONNECTED, true, true, false))
        assertEquals(Tap.TOGGLE, WidgetModel.tap(State.FAILED, true, true, false))
        // no saved server, no VPN permission, or an ended subscription: the app opens
        assertEquals(Tap.OPEN_APP, WidgetModel.tap(State.DISCONNECTED, false, true, false))
        assertEquals(Tap.OPEN_APP, WidgetModel.tap(State.DISCONNECTED, true, false, false))
        assertEquals(Tap.OPEN_APP, WidgetModel.tap(State.DISCONNECTED, true, true, true))
        assertEquals(Tap.OPEN_APP, WidgetModel.tap(State.FAILED, true, true, true))
        // disconnecting never needs anything, and is never blocked by an ended subscription
        assertEquals(Tap.TOGGLE, WidgetModel.tap(State.CONNECTED, false, false, true))
        assertEquals(Tap.TOGGLE, WidgetModel.tap(State.CONNECTING, true, true, true))
        // while it is already disconnecting a second tap waits
        assertEquals(Tap.WAIT, WidgetModel.tap(State.DISCONNECTING, true, true, false))
    }

    @Test
    fun noNumbersMeansNoUsage() {
        assertNull(WidgetModel.usage(null, now))
        assertNull(WidgetModel.usage(WidgetModel.Info(), now))
        assertFalse(WidgetModel.expired(null, now))
        assertFalse(WidgetModel.expired(WidgetModel.Info(), now))
    }

    @Test
    fun daysAreRoundedUpLikeHome() {
        val u = WidgetModel.usage(WidgetModel.Info(expireAtMs = now + 2 * day + 1), now)!!
        assertEquals(3, u.days)
        assertFalse(u.daysUnlimited)
        assertNull(u.bytes)
    }

    @Test
    fun unlimitedIsNotANumber() {
        val u = WidgetModel.usage(WidgetModel.Info(unlimitedTime = true, unlimitedData = true), now)!!
        assertTrue(u.daysUnlimited)
        assertTrue(u.dataUnlimited)
        assertNull(u.days)
        assertNull(u.bytes)
        assertFalse(WidgetModel.expired(WidgetModel.Info(unlimitedTime = true, unlimitedData = true), now))
    }

    @Test
    fun anEndedSubscriptionIsExpired() {
        assertTrue(WidgetModel.expired(WidgetModel.Info(expireAtMs = now - 1), now))
        assertTrue(WidgetModel.expired(WidgetModel.Info(expireAtMs = now), now))
        assertTrue(WidgetModel.expired(WidgetModel.Info(remainingBytes = 0), now))
        assertFalse(WidgetModel.expired(WidgetModel.Info(expireAtMs = now + day, remainingBytes = 1), now))
        // unlimited data with 0 bytes known is not "used up"
        assertFalse(WidgetModel.expired(WidgetModel.Info(remainingBytes = 0, unlimitedData = true), now))
    }

    @Test
    fun bytesAreReadable() {
        assertEquals("512 KB", WidgetModel.formatBytes(512 * 1024))
        assertEquals("320 MB", WidgetModel.formatBytes(320L * 1024 * 1024))
        assertEquals("1.5 GB", WidgetModel.formatBytes((1.5 * 1024 * 1024 * 1024).toLong()))
        assertEquals("25 GB", WidgetModel.formatBytes(25L * 1024 * 1024 * 1024))
        assertEquals("0 KB", WidgetModel.formatBytes(-1))
    }
}
