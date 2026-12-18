package com.studycompanion.study_companion.blocker

import android.Manifest
import android.app.Activity
import android.app.NotificationManager
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.content.pm.ResolveInfo
import android.net.Uri
import android.os.Build
import android.provider.Settings
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Handles the `study_companion/blocker` MethodChannel.
 *
 * Registered from [com.studycompanion.study_companion.MainActivity]; all heavy
 * work (foreground detection, overlay, notification) lives in
 * [BlockerService].
 */
class BlockerPlugin(
    private val activity: Activity,
    messenger: BinaryMessenger,
) : MethodChannel.MethodCallHandler {
    private val context: Context = activity.applicationContext
    private val channel = MethodChannel(messenger, CHANNEL)
    private var disposed = false

    fun register() {
        channel.setMethodCallHandler(this)
        BlockerEvents.setListener { event ->
            if (!disposed) {
                try {
                    channel.invokeMethod("onBlockerEvent", event)
                } catch (_: Exception) {
                    // Engine detached between the post and delivery.
                }
            }
        }
    }

    fun dispose() {
        disposed = true
        BlockerEvents.setListener(null)
        channel.setMethodCallHandler(null)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        try {
            when (call.method) {
                "hasUsageAccess" -> result.success(BlockerPermissions.hasUsageAccess(context))
                "openUsageAccessSettings" -> result.success(openUsageAccessSettings())
                "hasOverlayPermission" -> result.success(Settings.canDrawOverlays(context))
                "openOverlaySettings" -> result.success(openOverlaySettings())
                "startBlocker" -> {
                    val packages = call.argument<List<String>>("blockedPackages") ?: emptyList()
                    val minutes = call.argument<Number>("unlockMinutes")?.toDouble() ?: 0.0
                    val askNotification =
                        call.argument<Boolean>("requestNotificationPermission") ?: true
                    result.success(startBlocker(packages, minutes, askNotification))
                }
                "stopBlocker" -> {
                    context.stopService(Intent(context, BlockerService::class.java))
                    result.success(true)
                }
                "grantUnlock" -> {
                    val minutes = call.argument<Number>("unlockMinutes")?.toDouble() ?: 0.0
                    BlockerStore.grantUnlock(context, (minutes * 60_000.0).toLong())
                    result.success(true)
                }
                "getUnlockUntil" -> result.success(BlockerStore.unlockUntil(context))
                "hasNotificationPermission" ->
                    result.success(hasNotificationPermission())
                "wasNotificationPermissionAsked" ->
                    result.success(BlockerStore.notificationPermissionAsked(context))
                "openNotificationSettings" ->
                    result.success(openNotificationSettings())
                "clearBlockerData" -> {
                    context.stopService(Intent(context, BlockerService::class.java))
                    BlockerStore.clear(context)
                    result.success(true)
                }
                "isBlockerRunning" -> result.success(BlockerService.isRunning)
                "listLaunchablePackages" -> result.success(listLaunchablePackages())
                else -> result.notImplemented()
            }
        } catch (error: Exception) {
            result.error("blocker_error", error.message ?: error.javaClass.simpleName, null)
        }
    }

    /**
     * Whether notifications can actually reach the shade: the Android 13+
     * runtime permission AND the app-level toggle (which exists on every
     * version - a pre-13 student can still have notifications off, and the
     * Stop action would silently be missing).
     */
    private fun hasNotificationPermission(): Boolean {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
            activity.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) !=
            PackageManager.PERMISSION_GRANTED
        ) {
            return false
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            val manager = context.getSystemService(NotificationManager::class.java) ?: return true
            // The runtime grant is not delivery: the app toggle or the focus
            // channel can still be off, hiding the Stop action from the
            // shade (round 35 panel).
            if (!manager.areNotificationsEnabled()) return false
            val channel = manager.getNotificationChannel(BlockerService.CHANNEL_ID)
            return channel == null || channel.importance != NotificationManager.IMPORTANCE_NONE
        }
        return true
    }

    /** Recovery route after a denial: this app's notification settings. */
    private fun openNotificationSettings(): Boolean {
        val intent = Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS).apply {
            putExtra(Settings.EXTRA_APP_PACKAGE, context.packageName)
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        }
        return try {
            context.startActivity(intent)
            true
        } catch (_: Exception) {
            false
        }
    }

    private fun startBlocker(
        packages: List<String>,
        unlockMinutes: Double,
        requestNotificationPermission: Boolean,
    ): Boolean {
        if (!BlockerPermissions.hasUsageAccess(context)) {
            BlockerEvents.emit(
                "permissionNeeded",
                "Usage access is required to detect which app is in the foreground.",
            )
            return false
        }
        if (!Settings.canDrawOverlays(context)) {
            BlockerEvents.emit(
                "permissionNeeded",
                "Display over other apps is required to cover a blocked app.",
            )
            return false
        }
        val selected = packages
            .map { it.trim() }
            .filter { it.isNotEmpty() && it != context.packageName }
            .toSet()
        if (selected.isEmpty()) {
            BlockerEvents.emit("noApps", "Select at least one app to block.")
            return false
        }

        BlockerStore.setBlockedPackages(context, selected)
        BlockerStore.setUnlockUntil(
            context,
            System.currentTimeMillis() + (unlockMinutes * 60_000.0).toLong().coerceAtLeast(0L),
        )

        // The FGS notification is what carries the Stop action. Android 13+
        // can start the service without this permission, but the notification
        // would only appear in the Task Manager, so ask now, in context -
        // unless the student chose "Not now" on the priming dialog.
        // https://developer.android.com/develop/ui/views/notifications/notification-permission
        if (requestNotificationPermission) requestNotificationPermissionIfNeeded()

        val intent = Intent(context, BlockerService::class.java)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            context.startForegroundService(intent)
        } else {
            context.startService(intent)
        }
        return true
    }

    /**
     * Asks for POST_NOTIFICATIONS at most once per install, through the
     * Activity's own permission result path (forwarded from
     * [MainActivity.onRequestPermissionsResult] to
     * [onRequestPermissionsResult]).
     *
     * Starting the block never depends on the answer: if the student denies,
     * the service still runs and the Stop action is simply hidden from the
     * shade. The focus screen shows a Notifications tile with a settings route
     * when [hasNotificationPermission] is false, and a denial is also surfaced
     * as a `permissionNeeded` event (the same event type it already refreshes
     * on) with an explicit explanation.
     */
    private fun requestNotificationPermissionIfNeeded() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) return
        if (activity.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) ==
            PackageManager.PERMISSION_GRANTED
        ) {
            return
        }
        if (BlockerStore.notificationPermissionAsked(context)) {
            BlockerEvents.emit("permissionNeeded", NOTIFICATION_DENIED_MESSAGE)
            return
        }
        // The asked flag is set in onRequestPermissionsResult, after the
        // student actually answered: a dialog dismissed by a process kill must
        // not burn the only ask (round 22 panel).
        try {
            activity.requestPermissions(
                arrayOf(Manifest.permission.POST_NOTIFICATIONS),
                NOTIFICATION_REQUEST_CODE,
            )
        } catch (_: Exception) {
            // No visible activity (should not happen from the screen): the
            // FGS still runs, the notification just stays in the Task Manager
            // until the permission is granted elsewhere.
        }
    }

    /** Result of the POST_NOTIFICATIONS dialog requested above. */
    fun onRequestPermissionsResult(requestCode: Int, grantResults: IntArray) {
        if (requestCode != NOTIFICATION_REQUEST_CODE) return
        BlockerStore.setNotificationPermissionAsked(context)
        val granted = grantResults.isNotEmpty() &&
            grantResults[0] == PackageManager.PERMISSION_GRANTED
        if (!granted) {
            BlockerEvents.emit("permissionNeeded", NOTIFICATION_DENIED_MESSAGE)
            return
        }
        // The foreground-service notification was posted while the dialog was
        // still open (permission denied), so the shade never received it.
        // Re-deliver the start command now that the grant landed: the service
        // rebuilds the same notification and the Stop action becomes visible.
        if (BlockerService.isRunning) {
            val intent = Intent(context, BlockerService::class.java)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                context.startForegroundService(intent)
            } else {
                context.startService(intent)
            }
        }
    }

    /**
     * Launcher-visible apps the student can pick to block.
     *
     * `queryIntentActivities` returns only apps this app may see. The manifest
     * declares a MAIN/LAUNCHER `<queries>` intent instead of the broad
     * `QUERY_ALL_PACKAGES` permission, so the result is exactly the apps with a
     * launcher entry.
     * https://developer.android.com/training/package-visibility/declaring#intent-filter-signature
     */
    @Suppress("DEPRECATION")
    private fun listLaunchablePackages(): List<Map<String, String>> {
        val packageManager = context.packageManager
        val launcherIntent = Intent(Intent.ACTION_MAIN)
            .addCategory(Intent.CATEGORY_LAUNCHER)
        val activities: List<ResolveInfo> =
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                packageManager.queryIntentActivities(
                    launcherIntent,
                    PackageManager.ResolveInfoFlags.of(0L),
                )
            } else {
                packageManager.queryIntentActivities(launcherIntent, 0)
            }
        return activities
            .mapNotNull { info ->
                val packageName = info.activityInfo?.packageName ?: return@mapNotNull null
                // Blocking ourselves is meaningless; the service filters it too.
                if (packageName == context.packageName) return@mapNotNull null
                val label = info.loadLabel(packageManager)?.toString()?.trim().orEmpty()
                packageName to label.ifEmpty { packageName }
            }
            // Several launcher activities can belong to one package.
            .distinctBy { it.first }
            .sortedWith(compareBy(String.CASE_INSENSITIVE_ORDER) { it.second })
            .map { (packageName, label) ->
                mapOf("package" to packageName, "label" to label)
            }
    }

    /**
     * Opens the Usage Access list. The documented action takes no package data,
     * so this shows the system list where the student finds Study Companion.
     * https://developer.android.com/reference/android/provider/Settings#ACTION_USAGE_ACCESS_SETTINGS
     */
    private fun openUsageAccessSettings(): Boolean {
        val intent = Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        return try {
            context.startActivity(intent)
            true
        } catch (_: Exception) {
            false
        }
    }

    private fun openOverlaySettings(): Boolean {
        val intent = Intent(
            Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
            Uri.parse("package:${context.packageName}"),
        ).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        return try {
            context.startActivity(intent)
            true
        } catch (_: Exception) {
            false
        }
    }

    private companion object {
        const val CHANNEL = "study_companion/blocker"
        const val NOTIFICATION_REQUEST_CODE = 4102
        const val NOTIFICATION_DENIED_MESSAGE =
            "Notifications are off, so the Stop action is hidden from the " +
                "notification shade. Stop the focus block from this screen, or " +
                "allow notifications in system settings."
    }
}
