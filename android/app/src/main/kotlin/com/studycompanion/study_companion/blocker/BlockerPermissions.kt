package com.studycompanion.study_companion.blocker

import android.app.AppOpsManager
import android.content.Context
import android.os.Process

/** Special-access checks shared by the plugin and the service. */
internal object BlockerPermissions {
    /**
     * `PACKAGE_USAGE_STATS` is an app-op permission: declaring it in the
     * manifest only states intent; the user grants it in Settings
     * (`Settings.ACTION_USAGE_ACCESS_SETTINGS`).
     * https://developer.android.com/reference/android/app/usage/UsageStatsManager
     */
    fun hasUsageAccess(context: Context): Boolean {
        val appOps = context.getSystemService(Context.APP_OPS_SERVICE) as AppOpsManager
        val mode = appOps.checkOpNoThrow(
            AppOpsManager.OPSTR_GET_USAGE_STATS,
            Process.myUid(),
            context.packageName,
        )
        return mode == AppOpsManager.MODE_ALLOWED
    }
}
