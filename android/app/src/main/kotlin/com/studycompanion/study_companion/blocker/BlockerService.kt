package com.studycompanion.study_companion.blocker

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.app.usage.UsageEvents
import android.app.usage.UsageStatsManager
import android.content.Intent
import android.content.pm.ServiceInfo
import android.graphics.Color
import android.graphics.PixelFormat
import android.graphics.drawable.Icon
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.provider.Settings
import android.util.Log
import android.view.Gravity
import android.view.View
import android.widget.Toast
import android.view.WindowManager
import android.widget.Button
import android.widget.LinearLayout
import android.widget.TextView
import com.studycompanion.study_companion.MainActivity
import com.studycompanion.study_companion.R
import android.text.format.DateFormat
import java.util.Date

/**
 * Foreground service that enforces the focus block.
 *
 * ## Mechanism: overlay, not a gate activity
 *
 * A normal app cannot stop another app. The two documented-ish options are:
 *
 * 1. **Launch a gate Activity over the blocked app.** Background activity
 *    launches are restricted since Android 10; holding `SYSTEM_ALERT_WINDOW`
 *    is one of the listed exceptions, but the gate is a normal activity the
 *    user can escape with Home, and Android 15 tightened related launches.
 *    https://developer.android.com/guide/components/activities/background-starts
 * 2. **Draw a `TYPE_APPLICATION_OVERLAY` window** while the blocked package is
 *    foreground. `SYSTEM_ALERT_WINDOW` is exactly the permission for this:
 *    "Allows an app to create windows using the type
 *    TYPE_APPLICATION_OVERLAY, shown on top of all other apps."
 *    https://developer.android.com/reference/android/Manifest.permission#SYSTEM_ALERT_WINDOW
 *
 * This service chooses (2): the overlay is not an activity, so it cannot be
 * dismissed with Home/Back, and it does not depend on the BAL exception. The
 * trade-off is that it needs the special "Display over other apps" grant, and
 * it is still a focus aid: force-stopping the app, revoking the permission, or
 * an OEM battery manager can end it. No AccessibilityService, no DeviceAdmin.
 *
 * ## Foreground service type
 *
 * Android 14+ requires a type. `specialUse` covers this case and needs
 * `FOREGROUND_SERVICE_SPECIAL_USE` plus a free-form subtype property that Play
 * reviews. Verified syntax:
 * https://developer.android.com/develop/background-work/services/fg-service-types
 *
 * Starting the service always happens from the visible Flutter screen (or a
 * notification action), never from the background, so the Android 12+ FGS
 * background-start restriction does not apply. The Android 15 narrowing of the
 * `SYSTEM_ALERT_WINDOW` FGS exemption is documented at
 * https://developer.android.com/about/versions/15/behavior-changes-15
 */
class BlockerService : Service() {
    private val handler = Handler(Looper.getMainLooper())

    private var overlayView: View? = null
    private var overlayPackage: String? = null
    private var blockedPackages: Set<String> = emptySet()
    private var foregroundPackage: String? = null
    private var lastQueryEnd = 0L
    private var screenInteractive = true
    private var stopped = false
    private var lastNotificationTitle: String? = null
    private var lastNotificationText: String? = null

    /**
     * Delay before the next poll, chosen by [tick].
     *
     * One second only while there is something to enforce. During an earned
     * unlock or with the screen off the service sleeps longer instead of
     * querying UsageEvents every second for no reason (round 27 panel).
     */
    private var nextPollDelayMs = POLL_INTERVAL_MS

    private val poll = object : Runnable {
        override fun run() {
            if (stopped) return
            try {
                tick()
            } catch (_: SecurityException) {
                // Permission revoked between the app-op check and the query.
                BlockerEvents.emit(
                    "permissionRevoked",
                    "Usage access was revoked, so the focus block stopped.",
                )
                updateNotification(
                    "Usage access needed",
                    "Grant usage access, then start the focus block again.",
                )
                stopSession()
                return
            } catch (error: Exception) {
                // A revoked permission must never crash the service.
                Log.w(TAG, "poll failed", error)
            }
            if (!stopped) handler.postDelayed(this, nextPollDelayMs)
        }
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onCreate() {
        super.onCreate()
        isRunning = true
        createNotificationChannel()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent?.action == ACTION_STOP) {
            stopSession()
            return START_NOT_STICKY
        }

        stopped = false
        startForegroundWithNotification()
        blockedPackages = BlockerStore.blockedPackages(this)
        if (blockedPackages.isEmpty()) {
            stopSession()
            return START_NOT_STICKY
        }

        lastQueryEnd = System.currentTimeMillis() - INITIAL_LOOKBACK_MS
        handler.removeCallbacks(poll)
        handler.post(poll)
        return START_NOT_STICKY
    }

    override fun onDestroy() {
        stopped = true
        handler.removeCallbacks(poll)
        removeOverlay()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            stopForeground(STOP_FOREGROUND_REMOVE)
        } else {
            @Suppress("DEPRECATION")
            stopForeground(true)
        }
        isRunning = false
        super.onDestroy()
    }

    private fun stopSession() {
        stopped = true
        handler.removeCallbacks(poll)
        stopSelf()
    }

    private fun tick() {
        nextPollDelayMs = POLL_INTERVAL_MS
        if (!BlockerPermissions.hasUsageAccess(this)) {
            // Degrade instead of crashing: remove the overlay, say why in the
            // notification, tell Flutter if an engine is attached, then stop.
            BlockerEvents.emit(
                "permissionRevoked",
                "Usage access was revoked, so the focus block stopped.",
            )
            updateNotification(
                "Usage access needed",
                "Grant usage access, then start the focus block again.",
            )
            stopSession()
            return
        }

        blockedPackages = BlockerStore.blockedPackages(this)
        if (blockedPackages.isEmpty()) {
            stopSession()
            return
        }

        val now = System.currentTimeMillis()
        val unlockUntil = BlockerStore.unlockUntil(this)
        if (unlockUntil > now) {
            // Earned focus time: no foreground polling and no blocking. Sleep
            // until the window ends instead of watching the clock every
            // second; the cap keeps a clock change or an extended unlock
            // noticed within a minute.
            removeOverlay()
            updateNotification(
                "Focus block unlocked",
                "Blocking pauses until ${formatTime(unlockUntil)}.",
            )
            nextPollDelayMs = (unlockUntil - now).coerceIn(POLL_INTERVAL_MS, UNLOCK_MAX_SLEEP_MS)
            return
        }

        if (!Settings.canDrawOverlays(this)) {
            // Nothing can be enforced without the overlay grant, and the
            // service would poll forever for no effect. End the session like
            // a revoked usage-access grant: tell Dart once and stop (the
            // student re-grants and starts again from the app).
            removeOverlay()
            BlockerEvents.emit(
                "permissionRevoked",
                "Overlay permission was revoked, so the focus block stopped.",
            )
            updateNotification(
                "Overlay permission needed",
                "Grant \"Display over other apps\", then start the focus block again.",
            )
            stopSession()
            return
        }

        updateNotification("Focus block running", "Blocked apps are covered until you unlock.")
        val current = currentForegroundPackage()
        foregroundPackage = current
        if (!screenInteractive) {
            // Nothing can be seen with the screen off; poll coarsely until
            // the interactive/keyguard events arrive.
            removeOverlay()
            nextPollDelayMs = SCREEN_OFF_POLL_MS
            return
        }

        if (current != null && current in blockedPackages && current != packageName) {
            showOverlay(current)
        } else {
            removeOverlay()
        }
    }

    /**
     * Returns the most recently resumed package.
     *
     * `queryEvents` is the event-level API; the daily `queryUsageStats`
     * aggregation used by `app_usage` is too coarse for real-time blocking
     * (research/04 §3.1). Both require `PACKAGE_USAGE_STATS`.
     * https://developer.android.com/reference/android/app/usage/UsageStatsManager
     */
    @Suppress("DEPRECATION")
    private fun currentForegroundPackage(): String? {
        val manager = getSystemService(UsageStatsManager::class.java) ?: return foregroundPackage
        val end = System.currentTimeMillis()
        val begin = if (lastQueryEnd == 0L) {
            end - INITIAL_LOOKBACK_MS
        } else {
            (lastQueryEnd - QUERY_OVERLAP_MS).coerceAtMost(end)
        }

        var latest = foregroundPackage
        var latestStamp = 0L
        // ACTIVITY_RESUMED (API 29+) is documented as the same event value as
        // the older MOVE_TO_FOREGROUND, so one constant works on every API.
        val resumedType = UsageEvents.Event.MOVE_TO_FOREGROUND
        try {
            val events = manager.queryEvents(begin, end) ?: return foregroundPackage
            val event = UsageEvents.Event()
            while (events.hasNextEvent()) {
                events.getNextEvent(event)
                when (event.eventType) {
                    resumedType -> {
                        if (event.timeStamp >= latestStamp) {
                            latestStamp = event.timeStamp
                            latest = event.packageName
                        }
                    }
                    UsageEvents.Event.SCREEN_NON_INTERACTIVE,
                    UsageEvents.Event.KEYGUARD_SHOWN -> screenInteractive = false
                    UsageEvents.Event.SCREEN_INTERACTIVE,
                    UsageEvents.Event.KEYGUARD_HIDDEN -> screenInteractive = true
                }
            }
        } catch (error: SecurityException) {
            throw error
        }
        lastQueryEnd = end

        if (latest == null) {
            // No resume event in the lookback window (e.g. the blocked app was
            // already open when the service started): fall back to the most
            // recently used package from the aggregated stats.
            latest = manager.queryUsageStats(
                UsageStatsManager.INTERVAL_DAILY,
                end - INITIAL_LOOKBACK_MS,
                end,
            )?.maxByOrNull { it.lastTimeUsed }?.packageName
        }
        return latest
    }

    @Suppress("DEPRECATION")
    private fun showOverlay(blockedPackage: String) {
        if (overlayView != null && overlayPackage == blockedPackage) return
        if (!Settings.canDrawOverlays(this)) return
        removeOverlay()

        val windowManager = getSystemService(WindowManager::class.java) ?: return
        val root = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            setBackgroundColor(0xF2101418.toInt())
            setPadding(dp(32), dp(32), dp(32), dp(32))
        }
        root.addView(
            TextView(this).apply {
                text = "Focus block"
                setTextColor(Color.WHITE)
                textSize = 28f
                gravity = Gravity.CENTER
            },
        )
        // The picker shows launcher labels; the one screen the student is
        // forced to stare at must not be the only place showing a package
        // name (round 35 panel).
        val blockedLabel = try {
            packageManager.getApplicationLabel(
                packageManager.getApplicationInfo(blockedPackage, 0),
            ).toString()
        } catch (_: Exception) {
            blockedPackage
        }
        root.addView(
            TextView(this).apply {
                text = "$blockedLabel is blocked.\nFinish your due reviews to earn focus time."
                setTextColor(0xFFCCD6E0.toInt())
                textSize = 16f
                gravity = Gravity.CENTER
                setPadding(0, dp(12), 0, dp(24))
            },
        )
        root.addView(
            Button(this).apply {
                text = "Open Study Companion"
                setOnClickListener { openApp() }
            },
        )

        val type = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
        } else {
            WindowManager.LayoutParams.TYPE_PHONE
        }
        val params = WindowManager.LayoutParams(
            WindowManager.LayoutParams.MATCH_PARENT,
            WindowManager.LayoutParams.MATCH_PARENT,
            type,
            WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN or
                WindowManager.LayoutParams.FLAG_LAYOUT_NO_LIMITS or
                WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE,
            PixelFormat.OPAQUE,
        ).apply {
            gravity = Gravity.TOP or Gravity.START
        }

        try {
            windowManager.addView(root, params)
            overlayView = root
            overlayPackage = blockedPackage
        } catch (error: Exception) {
            Log.w(TAG, "could not add overlay", error)
        }
    }

    private fun removeOverlay() {
        val view = overlayView ?: return
        try {
            getSystemService(WindowManager::class.java)?.removeView(view)
        } catch (error: Exception) {
            Log.w(TAG, "could not remove overlay", error)
        }
        overlayView = null
        overlayPackage = null
    }

    private fun openApp() {
        try {
            startActivity(
                Intent(this, MainActivity::class.java)
                    .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP),
            )
            removeOverlay()
        } catch (error: Exception) {
            // Keep the overlay (the block still enforces) and say why the tap
            // did nothing instead of swallowing it: a background-launch
            // restriction made this a silent no-op (round 35 panel).
            Log.w(TAG, "could not open the app", error)
            Toast.makeText(
                this,
                "Could not open Study Companion - open it from the launcher",
                Toast.LENGTH_LONG,
            ).show()
        }
    }

    private fun dp(value: Int): Int = (value * resources.displayMetrics.density).toInt()

    private fun startForegroundWithNotification() {
        val title = "Focus block running"
        val text = "Blocked apps are covered until you unlock."
        lastNotificationTitle = title
        lastNotificationText = text
        val notification = buildNotification(title, text)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            startForeground(
                NOTIFICATION_ID,
                notification,
                ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE,
            )
        } else {
            startForeground(NOTIFICATION_ID, notification)
        }
    }

    private fun updateNotification(title: String, text: String) {
        if (title == lastNotificationTitle && text == lastNotificationText) return
        lastNotificationTitle = title
        lastNotificationText = text
        val manager = getSystemService(NotificationManager::class.java) ?: return
        // Silently ignored when POST_NOTIFICATIONS is denied; the service keeps
        // running and the user can still stop it from the Flutter screen.
        manager.notify(NOTIFICATION_ID, buildNotification(title, text))
    }

    private fun buildNotification(title: String, text: String): Notification {
        val openIntent = PendingIntent.getActivity(
            this,
            0,
            Intent(this, MainActivity::class.java)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val stopIntent = PendingIntent.getService(
            this,
            1,
            Intent(this, BlockerService::class.java).setAction(ACTION_STOP),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        @Suppress("DEPRECATION")
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(this, CHANNEL_ID)
        } else {
            Notification.Builder(this)
        }
        return builder
            .setSmallIcon(R.drawable.ic_focus_block)
            .setContentTitle(title)
            .setContentText(text)
            .setContentIntent(openIntent)
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .setCategory(Notification.CATEGORY_SERVICE)
            .addAction(
                Notification.Action.Builder(
                    Icon.createWithResource(this, R.drawable.ic_focus_block),
                    "Stop",
                    stopIntent,
                ).build(),
            )
            .build()
    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val manager = getSystemService(NotificationManager::class.java) ?: return
        val channel = NotificationChannel(
            CHANNEL_ID,
            "Focus block",
            NotificationManager.IMPORTANCE_LOW,
        ).apply {
            description = "Persistent notice while the focus blocker runs."
            setShowBadge(false)
        }
        manager.createNotificationChannel(channel)
    }

    private fun formatTime(millis: Long): String =
        DateFormat.getTimeFormat(this).format(Date(millis))

    companion object {
        private const val TAG = "BlockerService"
        internal const val CHANNEL_ID = "study_companion_focus_block"
        private const val NOTIFICATION_ID = 4101
        // Two seconds instead of one: the tick queries UsageEvents and the
        // overlay grant on the main looper for the whole study session, and
        // the 1 s cadence doubled those wakeups for no visible gain - the
        // block screen still appears within two seconds (round 34 panel).
        private const val POLL_INTERVAL_MS = 2_000L
        private const val SCREEN_OFF_POLL_MS = 5_000L
        private const val UNLOCK_MAX_SLEEP_MS = 60_000L
        private const val INITIAL_LOOKBACK_MS = 5 * 60_000L
        private const val QUERY_OVERLAP_MS = 1_000L
        const val ACTION_STOP =
            "com.studycompanion.study_companion.blocker.STOP"

        @Volatile
        var isRunning: Boolean = false
            private set
    }
}
