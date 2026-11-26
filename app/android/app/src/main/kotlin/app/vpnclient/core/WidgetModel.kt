package app.vpnclient.core

import java.util.Locale
import kotlin.math.ceil

/**
 * What the home-screen widgets, the Quick Settings tile and the launcher shortcut show and do for a given
 * tunnel state. Pure Kotlin (no Android classes) so the mapping can be unit-tested on the JVM.
 * Nothing here invents a number: a figure the panel never sent is simply absent.
 */
object WidgetModel {
    /** The four looks of a widget (colour + icon). DISCONNECTING is shown like CONNECTING (busy). */
    enum class Look { IDLE, CONNECTING, CONNECTED, FAILED }

    /** The tunnel states the widgets care about (mirrors [Tunnel.State] without loading it). */
    enum class State { DISCONNECTED, CONNECTING, CONNECTED, DISCONNECTING, FAILED }

    /** What a tap does. */
    enum class Tap { TOGGLE, OPEN_APP, WAIT }

    /**
     * Usage numbers the app pushed from the subscription (see Dart `WidgetInfo`).
     * [expireAtMs] = 0 -> no expiry known; [remainingBytes] < 0 -> no data figure known.
     */
    data class Info(
        val expireAtMs: Long = 0,
        val unlimitedTime: Boolean = false,
        val remainingBytes: Long = -1,
        val unlimitedData: Boolean = false,
    ) {
        val hasTime get() = unlimitedTime || expireAtMs > 0
        val hasData get() = unlimitedData || remainingBytes >= 0
    }

    /** [days] null = unknown or unlimited; [bytes] null = unknown or unlimited. */
    data class Usage(val days: Int?, val daysUnlimited: Boolean, val bytes: Long?, val dataUnlimited: Boolean) {
        val isEmpty get() = days == null && !daysUnlimited && bytes == null && !dataUnlimited
    }

    fun look(state: State): Look = when (state) {
        State.CONNECTED -> Look.CONNECTED
        State.CONNECTING, State.DISCONNECTING -> Look.CONNECTING
        State.FAILED -> Look.FAILED
        State.DISCONNECTED -> Look.IDLE
    }

    /** True when the subscription has no time or no data left (according to the last numbers the app pushed). */
    fun expired(info: Info?, nowMs: Long): Boolean {
        if (info == null) return false
        val timeUp = !info.unlimitedTime && info.expireAtMs > 0 && info.expireAtMs <= nowMs
        val dataUp = !info.unlimitedData && info.remainingBytes == 0L
        return timeUp || dataUp
    }

    /** Remaining days (rounded up, as on Home) and data, or null when the app never pushed any figure. */
    fun usage(info: Info?, nowMs: Long): Usage? {
        if (info == null || (!info.hasTime && !info.hasData)) return null
        val days = if (info.unlimitedTime || info.expireAtMs <= 0) null
        else ceil(((info.expireAtMs - nowMs).coerceAtLeast(0)) / 86_400_000.0).toInt()
        val bytes = if (info.unlimitedData || info.remainingBytes < 0) null else info.remainingBytes
        return Usage(days, info.unlimitedTime, bytes, info.unlimitedData)
    }

    /**
     * What a tap on the connect button does. Never connects blindly: with no saved connection, without the VPN
     * permission or with an expired subscription the app opens instead (it can explain and fix that).
     */
    fun tap(state: State, hasSavedProfile: Boolean, permissionGranted: Boolean, expired: Boolean): Tap = when (state) {
        State.DISCONNECTING -> Tap.WAIT
        State.CONNECTED, State.CONNECTING -> Tap.TOGGLE // always allowed: disconnecting never needs anything
        else -> if (!hasSavedProfile || !permissionGranted || expired) Tap.OPEN_APP else Tap.TOGGLE
    }

    /** "1.5 GB", "320 MB" ... Latin digits, so a widget is readable the same way in every language. */
    fun formatBytes(bytes: Long): String {
        val b = bytes.coerceAtLeast(0).toDouble()
        val gb = 1024.0 * 1024 * 1024
        return when {
            b >= 1024 * gb -> String.format(Locale.ROOT, "%.1f TB", b / (1024 * gb))
            b >= 10 * gb -> String.format(Locale.ROOT, "%.0f GB", b / gb)
            b >= gb -> String.format(Locale.ROOT, "%.1f GB", b / gb)
            b >= 1024 * 1024 -> String.format(Locale.ROOT, "%.0f MB", b / (1024 * 1024))
            else -> String.format(Locale.ROOT, "%.0f KB", b / 1024)
        }
    }
}
