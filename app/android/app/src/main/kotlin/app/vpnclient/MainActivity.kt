package app.vpnclient

import android.Manifest
import android.app.KeyguardManager
import android.app.StatusBarManager
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import app.vpnclient.core.QuickTile
import app.vpnclient.core.TunnelWidget
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.drawable.Icon
import android.view.WindowManager
import app.vpnclient.core.CrashLog
import app.vpnclient.core.OpenVpnNative
import app.vpnclient.core.OpenWifi
import app.vpnclient.core.QuickToggle
import android.net.Uri
import android.net.VpnService
import android.os.Build
import android.os.PowerManager
import android.provider.Settings
import androidx.core.content.FileProvider
import app.vpnclient.core.Actions
import java.io.File
import app.vpnclient.core.AppList
import app.vpnclient.core.Probe
import app.vpnclient.core.StatsPolicy
import app.vpnclient.core.Surfaces
import app.vpnclient.core.Tunnel
import app.vpnclient.core.TunnelService
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

/**
 * Flutter <-> tunnel bridge.
 *   MethodChannel "app.vpnclient/tunnel": prepare(), start(config, name), stop(), snapshot()
 *   EventChannel  "app.vpnclient/tunnel/events": a map per state / traffic change
 */
class MainActivity : FlutterActivity() {
    companion object {
        private const val REQ_VPN = 4101
        private const val REQ_NOTIF = 4102
        private const val REQ_AUTH = 4103
    }

    private var pendingPrepare: MethodChannel.Result? = null
    private var intentChannel: MethodChannel? = null
    private var initialLink: String? = null
    private var initialRoute: String? = null

    /** Text of a link opened from another app (VIEW vless://…, or "share" text). */
    private fun linkOf(intent: Intent?): String? = when (intent?.action) {
        Intent.ACTION_VIEW -> intent.dataString
        Intent.ACTION_SEND -> intent.getStringExtra(Intent.EXTRA_TEXT)
        else -> null
    }?.takeIf { it.isNotBlank() && it.length < 200_000 }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        if (handleToggle(intent)) return
        if (handleRoute(intent)) return
        linkOf(intent)?.let { intentChannel?.invokeMethod("link", it) }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        Tunnel.appContext = applicationContext
        CrashLog.install(this)
        runCatching { Surfaces.publishShortcuts(this) }
        if (OpenWifi.enabled(this)) OpenWifi.register(this)
        handleToggle(intent)
        handleRoute(intent)
        initialLink = linkOf(intent)
        intentChannel = MethodChannel(messenger, "app.vpnclient/intent").apply {
            setMethodCallHandler { call, result ->
                when (call.method) {
                    "initial" -> {
                        result.success(initialLink)
                        initialLink = null
                    }
                    // a launcher shortcut that opened the app on a screen ("servers"), or null
                    "initialRoute" -> {
                        result.success(initialRoute)
                        initialRoute = null
                    }
                    else -> result.notImplemented()
                }
            }
        }

        MethodChannel(messenger, "app.vpnclient/tunnel").setMethodCallHandler { call, result ->
            when (call.method) {
                "prepare" -> prepare(result)
                "start" -> {
                    val config = call.argument<String>("config")
                    val name = call.argument<String>("name") ?: ""
                    if (config.isNullOrBlank()) {
                        result.error("bad_args", "config is empty", null)
                    } else if (VpnService.prepare(this) != null) {
                        result.error("no_permission", "VPN permission not granted", null)
                    } else {
                        TunnelService.start(
                            applicationContext, config, name, call.argument<String>("xray"),
                            call.argument<String>("engine") ?: TunnelService.ENGINE_SING_BOX,
                        )
                        result.success(null)
                    }
                }
                // Which optional engines this build carries (the OpenVPN 3 library is only in builds made with it on).
                "engines" -> Thread {
                    val ovpn = runCatching { OpenVpnNative.available }.getOrDefault(false)
                    runOnUiThread { result.success(mapOf("openvpn3" to ovpn)) }
                }.start()
                "stop" -> {
                    TunnelService.stop(applicationContext)
                    result.success(null)
                }
                "snapshot" -> result.success(Tunnel.snapshot.toMap())
                "selectOutbound" -> {
                    val group = call.argument<String>("group") ?: "proxy"
                    val tag = call.argument<String>("tag")
                    Thread {
                        try {
                            requireNotNull(tag) { "tag missing" }
                            Probe.select(group, tag)
                            runOnUiThread { result.success(null) }
                        } catch (e: Throwable) {
                            runOnUiThread { result.error("select_failed", e.message, null) }
                        }
                    }.start()
                }
                "groupSelected" -> {
                    val group = call.argument<String>("group") ?: "auto"
                    Thread {
                        val r = runCatching { Probe.selected(group) }.getOrNull()
                        runOnUiThread { result.success(r) }
                    }.start()
                }
                "probe" -> {
                    val config = call.argument<String>("config")
                    val xray = call.argument<String>("xray")
                    val group = call.argument<String>("group") ?: "probe"
                    val timeout = (call.argument<Int>("timeoutMs") ?: 15000).toLong()
                    Thread {
                        try {
                            val r = Probe.run(applicationContext, config, xray, group, timeout)
                            runOnUiThread { result.success(r) }
                        } catch (e: Throwable) {
                            runOnUiThread { result.error("probe_failed", e.message, null) }
                        }
                    }.start()
                }
                "filesDir" -> result.success(filesDir.absolutePath)
                "crashReport" -> Thread {
                    val r = runCatching { CrashLog.report(applicationContext) }.getOrElse { "(could not read: ${it.message})" }
                    runOnUiThread { result.success(r) }
                }.start()
                "setConnectOnBoot" -> {
                    QuickToggle.setConnectOnBoot(this, call.argument<Boolean>("on") == true)
                    result.success(null)
                }
                "connectOnBoot" -> result.success(QuickToggle.connectOnBoot(this))
                "requestAddTile" -> requestAddTile(result)
                // usage numbers for the widgets (JSON; null/empty clears them) - redraws only if something changed
                "setWidgetInfo" -> {
                    Surfaces.saveInfo(this, call.argument<String>("json"))
                    Surfaces.refreshAll(this)
                    result.success(null)
                }
                // "live speeds in the notification": stored natively so the service knows it without the app
                "setNotificationSpeeds" -> {
                    Surfaces.setSpeeds(this, call.argument<Boolean>("on") == true)
                    Tunnel.update { it } // redraws the notification now (adds or removes the speed line)
                    result.success(null)
                }
                "requestPinWidget" -> {
                    val mgr = AppWidgetManager.getInstance(this)
                    val ok = Build.VERSION.SDK_INT >= 26 && mgr.isRequestPinAppWidgetSupported &&
                        runCatching { mgr.requestPinAppWidget(ComponentName(this, TunnelWidget::class.java), null, null) }
                            .getOrDefault(false)
                    result.success(if (ok) "asked" else "unsupported")
                }
                "requestPinShortcut" -> {
                    val sm = getSystemService(android.content.pm.ShortcutManager::class.java)
                    val ok = Build.VERSION.SDK_INT >= 26 && sm.isRequestPinShortcutSupported && runCatching {
                        sm.requestPinShortcut(Surfaces.toggleShortcut(this), null)
                    }.getOrDefault(false)
                    result.success(if (ok) "asked" else "unsupported")
                }
                "openNotificationSettings" -> {
                    val ok = runCatching {
                        startActivity(
                            Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS).putExtra(Settings.EXTRA_APP_PACKAGE, packageName),
                        )
                    }.isSuccess
                    result.success(ok)
                }
                "setOpenWifiConnect" -> {
                    OpenWifi.set(this, call.argument<Boolean>("on") == true)
                    result.success(null)
                }
                // Device identity (Dart hashes the id with the brand salt; nothing is stored or sent from here).
                // ANDROID_ID needs no permission. Never IMEI, MAC, serial number or the advertising id.
                "deviceFacts" -> result.success(
                    mapOf(
                        "androidId" to Settings.Secure.getString(contentResolver, Settings.Secure.ANDROID_ID),
                        "model" to Build.MODEL,
                        "osName" to "Android",
                        "osVersion" to Build.VERSION.RELEASE,
                    ),
                )
                "powerSaveMode" -> result.success(getSystemService(PowerManager::class.java).isPowerSaveMode)
                // 1 s while the traffic numbers are on screen, slower otherwise, 0 = stopped (app in the background)
                "setStatsInterval" -> {
                    StatsPolicy.set((call.argument<Number>("ms") ?: 0).toLong())
                    result.success(null)
                }
                "batteryUnrestricted" ->
                    result.success(getSystemService(PowerManager::class.java).isIgnoringBatteryOptimizations(packageName))
                "requestUnrestricted" -> {
                    // the system's own "let this app run in the background?" dialog, else its list
                    val ok = runCatching {
                        @Suppress("BatteryLife")
                        startActivity(
                            Intent(Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS, Uri.parse("package:$packageName")),
                        )
                    }.isSuccess || runCatching {
                        startActivity(Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS))
                    }.isSuccess
                    result.success(ok)
                }
                "canQuickConnect" -> result.success(QuickToggle.canConnect(this))
                "secureScreen" -> {
                    if (call.argument<Boolean>("on") == true) {
                        window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
                    } else {
                        window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
                    }
                    result.success(null)
                }
                "deviceSecure" -> result.success(getSystemService(KeyguardManager::class.java).isDeviceSecure)
                "authenticate" -> authenticate(result, call.argument<String>("title") ?: "")
                "openVpnSettings" -> {
                    val ok = runCatching { startActivity(Intent(Settings.ACTION_VPN_SETTINGS)) }.isSuccess ||
                        runCatching { startActivity(Intent(Settings.ACTION_WIRELESS_SETTINGS)) }.isSuccess
                    result.success(ok)
                }
                "listApps" -> Thread {
                    val r = runCatching { AppList.launchable(this) }
                    runOnUiThread {
                        r.onSuccess { result.success(it) }.onFailure { result.error("apps_failed", it.message, null) }
                    }
                }.start()
                else -> result.notImplemented()
            }
        }

        EventChannel(messenger, "app.vpnclient/tunnel/events").setStreamHandler(
            object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
                    Tunnel.listener = { events.success(it.toMap()) }
                }

                override fun onCancel(arguments: Any?) {
                    Tunnel.listener = null
                }
            },
        )

        MethodChannel(messenger, "app.vpnclient/updater").setMethodCallHandler { call, result ->
            when (call.method) {
                "getCacheDir" -> result.success(cacheDir.absolutePath)
                "installApk" -> {
                    val path = call.argument<String>("path")
                    if (path.isNullOrBlank()) {
                        result.error("bad_args", "apk path is empty", null)
                    } else {
                        installApk(path, result)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun installApk(path: String, result: MethodChannel.Result) {
        val file = File(path)
        if (!file.exists() || !file.isFile) {
            result.error("not_found", "APK file not found", null)
            return
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O && !packageManager.canRequestPackageInstalls()) {
            val permIntent = Intent(
                Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                Uri.parse("package:$packageName"),
            ).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            runCatching { startActivity(permIntent) }
            result.success("permission_required")
            return
        }
        try {
            val contentUri = FileProvider.getUriForFile(this, "$packageName.nox.updater", file)
            val installIntent = Intent(Intent.ACTION_VIEW).apply {
                setDataAndType(contentUri, "application/vnd.android.package-archive")
                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            }
            startActivity(installIntent)
            result.success("launched")
        } catch (e: Throwable) {
            result.error("install_failed", e.message ?: "Failed to launch installer", null)
        }
    }

    private var pendingAuth: MethodChannel.Result? = null

    /**
     * App lock: Android's own lock screen check (fingerprint, face, PIN, pattern — whatever the
     * user set up). Answers true / false; "no_lock" when the phone has no screen lock at all.
     */
    private fun authenticate(result: MethodChannel.Result, title: String) {
        val km = getSystemService(KeyguardManager::class.java)
        if (!km.isDeviceSecure) {
            result.error("no_lock", "the phone has no screen lock", null)
            return
        }
        @Suppress("DEPRECATION")
        val intent = km.createConfirmDeviceCredentialIntent(title, null)
        if (intent == null) {
            result.success(true)
            return
        }
        pendingAuth?.success(false)
        pendingAuth = result
        @Suppress("DEPRECATION")
        startActivityForResult(intent, REQ_AUTH)
    }

    /** Launcher shortcut "connect / disconnect": acts without opening the app when it can. */
    private fun handleToggle(intent: Intent?): Boolean {
        if (intent?.action != Actions.of(this, "TOGGLE")) return false
        Tunnel.appContext = applicationContext
        val r = QuickToggle.toggle(this)
        if (r != QuickToggle.Result.NEEDS_APP) moveTaskToBack(true)
        return true
    }

    /** Launcher shortcut "Servers" (and the tile's long press): the app opens on that screen. */
    private fun handleRoute(intent: Intent?): Boolean {
        val route = when (intent?.action) {
            Actions.of(this, "SERVERS") -> "servers"
            else -> return false
        }
        initialRoute = route
        intentChannel?.invokeMethod("route", route)
        return true
    }

    /** Android 13+: the system's own "add this tile?" dialog. Answers added / already / not_added / unsupported. */
    private fun requestAddTile(result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT < 33) {
            result.success("unsupported")
            return
        }
        val sbm = getSystemService(StatusBarManager::class.java)
        runCatching {
            sbm.requestAddTileService(
                ComponentName(this, QuickTile::class.java),
                getString(R.string.app_short_name),
                Icon.createWithResource(this, R.drawable.ic_tile_brand),
                mainExecutor,
            ) { code ->
                result.success(
                    when (code) {
                        StatusBarManager.TILE_ADD_REQUEST_RESULT_TILE_ADDED -> "added"
                        StatusBarManager.TILE_ADD_REQUEST_RESULT_TILE_ALREADY_ADDED -> "already"
                        StatusBarManager.TILE_ADD_REQUEST_RESULT_TILE_NOT_ADDED -> "not_added"
                        else -> "unsupported"
                    },
                )
            }
        }.onFailure { result.success("unsupported") }
    }

    /** Asks for the VPN permission (system dialog) and, on Android 13+, for notifications. */
    private fun prepare(result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT >= 33 &&
            checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED
        ) {
            requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), REQ_NOTIF)
        }
        val intent = VpnService.prepare(this)
        if (intent == null) {
            result.success(true)
            return
        }
        pendingPrepare?.success(false)
        pendingPrepare = result
        @Suppress("DEPRECATION")
        startActivityForResult(intent, REQ_VPN)
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        @Suppress("DEPRECATION")
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == REQ_VPN) {
            pendingPrepare?.success(resultCode == RESULT_OK)
            pendingPrepare = null
        }
        if (requestCode == REQ_AUTH) {
            pendingAuth?.success(resultCode == RESULT_OK)
            pendingAuth = null
        }
    }
}
