package pl.gihome.gi_home

import android.Manifest
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.ClipData
import android.content.ClipDescription
import android.content.ClipboardManager
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.net.wifi.WifiManager
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.os.PersistableBundle
import android.provider.Settings
import android.view.WindowManager
import androidx.core.app.NotificationManagerCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Serves the app's method channel (lib/src/core/platform/gi_platform_channel.dart):
 * the API level, the app's system settings page and the runtime request for
 * NEARBY_WIFI_DEVICES (local network protection, plan §9.4); and the
 * `gi_home/secure` channel (lib/src/core/platform/secure_display.dart):
 * FLAG_SECURE while a secret is shown and a sensitive, self-clearing clip.
 */
class MainActivity : FlutterActivity() {
    private var pendingPermission: MethodChannel.Result? = null
    private var pendingNotificationPermission: MethodChannel.Result? = null
    private var multicastLock: WifiManager.MulticastLock? = null
    private var platformChannel: MethodChannel? = null
    private var pendingDeepLink: String? = null

    /** Lookups that hold the lock now; it is released with the last one. */
    private var multicastLockHolders = 0

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        ensureDefaultNotificationChannels()
        captureDeepLink(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        val link = extractDeepLink(intent) ?: return
        val channel = platformChannel
        if (channel != null) {
            channel.invokeMethod("deepLink", link)
        } else {
            pendingDeepLink = link
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
        platformChannel = channel
        channel.setMethodCallHandler { call, result ->
                when (call.method) {
                    "sdkInt" -> result.success(Build.VERSION.SDK_INT)
                    "openAppSettings" -> result.success(openAppSettings())
                    "openNotificationSettings" -> result.success(openNotificationSettings())
                    "requestNearbyWifiDevices" -> requestNearbyWifiDevices(result)
                    "notificationPermissionStatus" -> result.success(notificationPermissionStatus())
                    "requestNotificationPermission" -> requestNotificationPermission(result)
                    "ensureNotificationChannels" -> {
                        ensureNotificationChannels(
                            infoName = call.argument<String>("infoName") ?: "Informacje",
                            infoDesc = call.argument<String>("infoDesc") ?: "",
                            warningName = call.argument<String>("warningName") ?: "Ostrzeżenia",
                            warningDesc = call.argument<String>("warningDesc") ?: "",
                            criticalName = call.argument<String>("criticalName") ?: "Alarmy krytyczne",
                            criticalDesc = call.argument<String>("criticalDesc") ?: "",
                        )
                        result.success(null)
                    }
                    "takeInitialDeepLink" -> {
                        val link = pendingDeepLink
                        pendingDeepLink = null
                        result.success(link)
                    }
                    "acquireMulticastLock" -> result.success(acquireMulticastLock())
                    "releaseMulticastLock" -> {
                        releaseMulticastLock()
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SECURE_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "setSecure" -> {
                        if (call.argument<Boolean>("secure") == true) {
                            window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
                        } else {
                            window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
                        }
                        result.success(null)
                    }
                    "copySensitive" -> result.success(
                        copySensitive(
                            call.argument<String>("text") ?: "",
                            call.argument<Number>("clearAfterMs")?.toLong() ?: 60_000L,
                        ),
                    )
                    else -> result.notImplemented()
                }
            }
    }

    /** Copies [text] marked sensitive; clears it after [clearAfterMs] if unchanged. */
    private fun copySensitive(text: String, clearAfterMs: Long): Boolean {
        val clipboard = getSystemService(Context.CLIPBOARD_SERVICE) as? ClipboardManager
            ?: return false
        val clip = ClipData.newPlainText("", text)
        clip.description.extras = PersistableBundle().apply {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                putBoolean(ClipDescription.EXTRA_IS_SENSITIVE, true)
            } else {
                putBoolean("android.content.extra.IS_SENSITIVE", true)
            }
        }
        clipboard.setPrimaryClip(clip)
        Handler(Looper.getMainLooper()).postDelayed({
            val current = clipboard.primaryClip?.getItemAt(0)?.text?.toString()
            if (current == text) {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                    clipboard.clearPrimaryClip()
                } else {
                    clipboard.setPrimaryClip(ClipData.newPlainText("", ""))
                }
            }
        }, clearAfterMs)
        return true
    }

    /**
     * Many phones drop multicast packets unless an app holds a multicast
     * lock; the multicast DNS fallback (mdnsFallback flag) takes it for the
     * length of one lookup. `true` if the lock is held.
     */
    private fun acquireMulticastLock(): Boolean {
        multicastLock?.let {
            if (it.isHeld) {
                multicastLockHolders++
                return true
            }
            return false
        }
        val wifi = applicationContext.getSystemService(Context.WIFI_SERVICE) as? WifiManager
            ?: return false
        val lock = wifi.createMulticastLock("gi_home_mdns").apply {
            setReferenceCounted(false)
        }
        return try {
            lock.acquire()
            multicastLock = lock
            multicastLockHolders = 1
            true
        } catch (e: SecurityException) {
            false
        }
    }

    private fun releaseMulticastLock() {
        if (multicastLockHolders > 1) {
            multicastLockHolders--
            return
        }
        multicastLockHolders = 0
        multicastLock?.let { if (it.isHeld) it.release() }
        multicastLock = null
    }

    override fun onDestroy() {
        multicastLockHolders = 0
        releaseMulticastLock()
        super.onDestroy()
    }

    private fun openAppSettings(): Boolean {
        val intent = Intent(
            Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
            Uri.fromParts("package", packageName, null),
        ).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        return try {
            startActivity(intent)
            true
        } catch (e: android.content.ActivityNotFoundException) {
            false
        }
    }

    private fun requestNearbyWifiDevices(result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) {
            result.success(GRANTED)
            return
        }
        val permission = Manifest.permission.NEARBY_WIFI_DEVICES
        if (checkSelfPermission(permission) == PackageManager.PERMISSION_GRANTED) {
            result.success(GRANTED)
            return
        }
        if (pendingPermission != null) {
            result.error("busy", "A permission request is already showing", null)
            return
        }
        pendingPermission = result
        requestPermissions(arrayOf(permission), NEARBY_REQUEST_CODE)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == NOTIFICATION_REQUEST_CODE) {
            val result = pendingNotificationPermission ?: return
            pendingNotificationPermission = null
            val answer = when {
                grantResults.firstOrNull() == PackageManager.PERMISSION_GRANTED &&
                    NotificationManagerCompat.from(this).areNotificationsEnabled() -> GRANTED
                grantResults.isNotEmpty() && Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
                    !shouldShowRequestPermissionRationale(Manifest.permission.POST_NOTIFICATIONS) ->
                    "permanentlyDenied"
                else -> "denied"
            }
            result.success(answer)
            return
        }
        if (requestCode != NEARBY_REQUEST_CODE) return
        val result = pendingPermission ?: return
        pendingPermission = null
        val answer = when {
            grantResults.firstOrNull() == PackageManager.PERMISSION_GRANTED -> GRANTED
            // Without a rationale to show, the system will not ask again.
            grantResults.isNotEmpty() && Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
                !shouldShowRequestPermissionRationale(Manifest.permission.NEARBY_WIFI_DEVICES) ->
                "permanentlyDenied"
            else -> "denied"
        }
        result.success(answer)
    }

    private fun extractDeepLink(intent: Intent?): String? {
        val data = intent?.data ?: return null
        return if (data.scheme == "gihome") data.toString() else null
    }

    private fun captureDeepLink(intent: Intent?) {
        extractDeepLink(intent)?.let { pendingDeepLink = it }
    }

    private fun ensureDefaultNotificationChannels() {
        ensureNotificationChannels(
            infoName = "Informacje",
            infoDesc = "Komunikaty informacyjne z systemu GI Home",
            warningName = "Ostrzeżenia",
            warningDesc = "Ostrzeżenia o urządzeniach i połączeniu",
            criticalName = "Alarmy krytyczne",
            criticalDesc = "Pilne alarmy kotła i bezpieczeństwa",
        )
    }

    private fun ensureNotificationChannels(
        infoName: String,
        infoDesc: String,
        warningName: String,
        warningDesc: String,
        criticalName: String,
        criticalDesc: String,
    ) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val manager = getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager
            ?: return
        val info = NotificationChannel(
            CHANNEL_INFO,
            infoName,
            NotificationManager.IMPORTANCE_DEFAULT,
        ).apply {
            description = infoDesc
            enableVibration(false)
        }
        val warning = NotificationChannel(
            CHANNEL_WARNING,
            warningName,
            NotificationManager.IMPORTANCE_HIGH,
        ).apply {
            description = warningDesc
            enableVibration(true)
        }
        val critical = NotificationChannel(
            CHANNEL_CRITICAL,
            criticalName,
            NotificationManager.IMPORTANCE_HIGH,
        ).apply {
            description = criticalDesc
            enableVibration(true)
            lockscreenVisibility = Notification.VISIBILITY_PUBLIC
        }
        manager.createNotificationChannels(listOf(info, warning, critical))
    }

    private fun notificationPermissionStatus(): String {
        val enabled = NotificationManagerCompat.from(this).areNotificationsEnabled()
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) {
            return if (enabled) GRANTED else "denied"
        }
        if (checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) ==
            PackageManager.PERMISSION_GRANTED &&
            enabled
        ) {
            return GRANTED
        }
        val prefs = getSharedPreferences("gi_home_push", Context.MODE_PRIVATE)
        val requested = prefs.getBoolean("notif_perm_requested", false)
        return if (!requested) "notDetermined" else "denied"
    }

    private fun requestNotificationPermission(result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) {
            result.success(notificationPermissionStatus())
            return
        }
        val permission = Manifest.permission.POST_NOTIFICATIONS
        if (checkSelfPermission(permission) == PackageManager.PERMISSION_GRANTED &&
            NotificationManagerCompat.from(this).areNotificationsEnabled()
        ) {
            result.success(GRANTED)
            return
        }
        if (pendingNotificationPermission != null) {
            result.error("busy", "A notification permission request is already showing", null)
            return
        }
        getSharedPreferences("gi_home_push", Context.MODE_PRIVATE)
            .edit()
            .putBoolean("notif_perm_requested", true)
            .apply()
        pendingNotificationPermission = result
        requestPermissions(arrayOf(permission), NOTIFICATION_REQUEST_CODE)
    }

    private fun openNotificationSettings(): Boolean {
        val intent = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS)
                .putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        } else {
            return openAppSettings()
        }
        return try {
            startActivity(intent)
            true
        } catch (e: android.content.ActivityNotFoundException) {
            openAppSettings()
        }
    }

    private companion object {
        const val CHANNEL = "pl.gihome.gi_home/platform"
        const val SECURE_CHANNEL = "gi_home/secure"
        const val CHANNEL_INFO = "gi_info"
        const val CHANNEL_WARNING = "gi_warning"
        const val CHANNEL_CRITICAL = "gi_critical"
        const val NEARBY_REQUEST_CODE = 4033
        const val NOTIFICATION_REQUEST_CODE = 4034
        const val GRANTED = "granted"
    }
}
