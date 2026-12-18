package com.studycompanion.study_companion.blocker

import android.content.Context
import android.content.SharedPreferences

/**
 * Small persisted state shared by [BlockerPlugin] and [BlockerService].
 *
 * The service can outlive the Flutter activity, so the blocked package list and
 * the unlock expiry cannot live only in memory. The running flag is *not*
 * persisted: [BlockerService.isRunning] is the source of truth, because a
 * force-stopped process would otherwise leave a stale "running" value.
 */
internal object BlockerStore {
    private const val PREFS = "study_companion_blocker"
    private const val KEY_PACKAGES = "blocked_packages"
    private const val KEY_UNLOCK_UNTIL = "unlock_until_millis"
    private const val KEY_NOTIFICATION_ASKED = "notification_permission_asked"

    private fun prefs(context: Context): SharedPreferences =
        context.applicationContext.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    fun blockedPackages(context: Context): Set<String> =
        prefs(context).getStringSet(KEY_PACKAGES, emptySet())?.toSet() ?: emptySet()

    fun setBlockedPackages(context: Context, packages: Collection<String>) {
        prefs(context).edit().putStringSet(KEY_PACKAGES, packages.toSet()).apply()
    }

    fun unlockUntil(context: Context): Long =
        prefs(context).getLong(KEY_UNLOCK_UNTIL, 0L)

    fun grantUnlock(context: Context, durationMillis: Long) {
        val until = System.currentTimeMillis() + durationMillis.coerceAtLeast(0L)
        prefs(context).edit().putLong(KEY_UNLOCK_UNTIL, until).apply()
    }

    fun setUnlockUntil(context: Context, untilMillis: Long) {
        prefs(context).edit().putLong(KEY_UNLOCK_UNTIL, untilMillis).apply()
    }

    /** Whether the Android 13+ notification permission was already requested. */
    fun notificationPermissionAsked(context: Context): Boolean =
        prefs(context).getBoolean(KEY_NOTIFICATION_ASKED, false)

    fun setNotificationPermissionAsked(context: Context) {
        prefs(context).edit().putBoolean(KEY_NOTIFICATION_ASKED, true).apply()
    }

    /** Wipes persisted blocker state. Erase-all stops the service first. */
    fun clear(context: Context) {
        prefs(context).edit().clear().apply()
    }
}
