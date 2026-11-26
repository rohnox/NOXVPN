package app.vpnclient.core

import android.app.ActivityManager
import android.app.ApplicationExitInfo
import android.content.Context
import android.os.Build
import java.io.File
import java.io.PrintWriter
import java.io.StringWriter
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

/**
 * Crash records shown in Settings > Advanced > Log > Crash (stay on the phone):
 *  - a Java/Kotlin crash: its stack trace, written just before the app dies
 *  - Android's own record of how the app's last runs ended (crash, native crash, "not
 *    responding", killed…), Android 11+
 * Go panics of the core are saved by the core itself (files/core/CrashReport-Core.log).
 */
object CrashLog {
    @Volatile
    private var installed = false

    private fun file(context: Context) = File(context.filesDir, "logs/crash-java.log")

    @Synchronized
    fun install(context: Context) {
        if (installed) return
        installed = true
        val app = context.applicationContext
        val previous = Thread.getDefaultUncaughtExceptionHandler()
        Thread.setDefaultUncaughtExceptionHandler { thread, error ->
            runCatching {
                val sw = StringWriter()
                error.printStackTrace(PrintWriter(sw))
                val f = file(app)
                f.parentFile?.mkdirs()
                if (f.length() > 256 * 1024) f.writeText("")
                f.appendText("${stamp(System.currentTimeMillis())}  thread ${thread.name}\n$sw\n")
            }
            previous?.uncaughtException(thread, error)
        }
    }

    private fun stamp(ms: Long) = SimpleDateFormat("yyyy-MM-dd HH:mm:ss", Locale.US).format(Date(ms))

    private fun reasonName(r: Int): String = when (r) {
        ApplicationExitInfo.REASON_ANR -> "ANR (not responding)"
        ApplicationExitInfo.REASON_CRASH -> "CRASH (Java/Kotlin)"
        ApplicationExitInfo.REASON_CRASH_NATIVE -> "CRASH_NATIVE (core / native code)"
        ApplicationExitInfo.REASON_EXIT_SELF -> "EXIT_SELF"
        ApplicationExitInfo.REASON_LOW_MEMORY -> "LOW_MEMORY"
        ApplicationExitInfo.REASON_SIGNALED -> "SIGNALED"
        ApplicationExitInfo.REASON_USER_REQUESTED -> "USER_REQUESTED (swiped away / force stop)"
        ApplicationExitInfo.REASON_USER_STOPPED -> "USER_STOPPED"
        ApplicationExitInfo.REASON_PERMISSION_CHANGE -> "PERMISSION_CHANGE"
        ApplicationExitInfo.REASON_EXCESSIVE_RESOURCE_USAGE -> "EXCESSIVE_RESOURCE_USAGE"
        ApplicationExitInfo.REASON_INITIALIZATION_FAILURE -> "INITIALIZATION_FAILURE"
        ApplicationExitInfo.REASON_DEPENDENCY_DIED -> "DEPENDENCY_DIED"
        ApplicationExitInfo.REASON_OTHER -> "OTHER"
        else -> "UNKNOWN ($r)"
    }

    /** Text report: the app's last exits (Android 11+), then the saved Java crash traces. */
    fun report(context: Context): String {
        val out = StringBuilder()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            val am = context.getSystemService(ActivityManager::class.java)
            val exits = runCatching { am.getHistoricalProcessExitReasons(null, 0, 6) }.getOrDefault(emptyList())
            out.append("== how the app's last runs ended (Android)\n")
            if (exits.isEmpty()) out.append("(none recorded)\n")
            for (e in exits) {
                out.append("${stamp(e.timestamp)}  ${reasonName(e.reason)}  status=${e.status}  ${e.description ?: ""}\n")
                // ANR traces are text; a native tombstone is binary (only its reason is shown)
                if (e.reason == ApplicationExitInfo.REASON_ANR) {
                    val trace = runCatching {
                        e.traceInputStream?.bufferedReader()?.use { r -> r.readText().take(6000) }
                    }.getOrNull()
                    if (!trace.isNullOrBlank()) out.append(trace).append("\n")
                }
            }
        }
        val f = file(context)
        out.append("\n== Java/Kotlin crashes\n")
        out.append(if (f.exists() && f.length() > 0) f.readText().takeLast(12000) else "(none)\n")
        return out.toString()
    }
}
