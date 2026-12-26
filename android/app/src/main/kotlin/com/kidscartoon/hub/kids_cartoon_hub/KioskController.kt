package com.kidscartoon.hub.kids_cartoon_hub

import android.app.Activity
import android.app.ActivityManager
import android.app.admin.DevicePolicyManager
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings
import android.view.View
import android.view.WindowInsets
import android.view.WindowInsetsController
import android.view.WindowManager

/**
 * Level 1 (immersive sticky, keep screen on) and Level 2 (lock task when a
 * device policy allows it) restrictions (REST-01..03). Calls are never
 * blocked: nothing here touches telephony.
 */
class KioskController(private val activity: Activity) {
    var active = false
        private set

    fun enter(keepScreenOn: Boolean) {
        active = true
        applyImmersive()
        if (keepScreenOn) {
            activity.window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        }
    }

    fun exit() {
        active = false
        activity.window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        showSystemBars()
    }

    /** Called again on every focus gain, because some skins (XOS, HiOS)
     *  drop immersive mode after dialogs or gestures. */
    fun applyImmersive() {
        if (!active) return
        val window = activity.window
        if (Build.VERSION.SDK_INT >= 30) {
            window.insetsController?.let {
                it.hide(WindowInsets.Type.statusBars() or WindowInsets.Type.navigationBars())
                it.systemBarsBehavior = WindowInsetsController.BEHAVIOR_SHOW_TRANSIENT_BARS_BY_SWIPE
            }
        } else {
            @Suppress("DEPRECATION")
            window.decorView.systemUiVisibility = (
                View.SYSTEM_UI_FLAG_IMMERSIVE_STICKY
                    or View.SYSTEM_UI_FLAG_FULLSCREEN
                    or View.SYSTEM_UI_FLAG_HIDE_NAVIGATION
                    or View.SYSTEM_UI_FLAG_LAYOUT_STABLE
                    or View.SYSTEM_UI_FLAG_LAYOUT_HIDE_NAVIGATION
                    or View.SYSTEM_UI_FLAG_LAYOUT_FULLSCREEN
                )
        }
    }

    private fun showSystemBars() {
        val window = activity.window
        if (Build.VERSION.SDK_INT >= 30) {
            window.insetsController?.show(
                WindowInsets.Type.statusBars() or WindowInsets.Type.navigationBars(),
            )
        } else {
            @Suppress("DEPRECATION")
            window.decorView.systemUiVisibility = View.SYSTEM_UI_FLAG_LAYOUT_STABLE
        }
    }

    private fun dpm(): DevicePolicyManager? =
        activity.getSystemService(Context.DEVICE_POLICY_SERVICE) as? DevicePolicyManager

    fun capabilities(): Map<String, Any?> {
        val dpm = dpm()
        val pkg = activity.packageName
        return mapOf(
            "isDeviceOwner" to (dpm?.isDeviceOwnerApp(pkg) ?: false),
            "isLockTaskPermitted" to (dpm?.isLockTaskPermitted(pkg) ?: false),
            "sdkInt" to Build.VERSION.SDK_INT,
            "manufacturer" to (Build.MANUFACTURER ?: "").lowercase(),
        )
    }

    /** Starts lock task only when a device policy allows it (no pinning
     *  prompt on personal phones). Returns true if lock task is active. */
    fun startLockTask(): Boolean {
        val permitted = dpm()?.isLockTaskPermitted(activity.packageName) ?: false
        if (!permitted) return false
        return try {
            activity.startLockTask()
            true
        } catch (e: Exception) {
            false
        }
    }

    fun stopLockTask() {
        if (!isInLockTask()) return
        try {
            activity.stopLockTask()
        } catch (e: Exception) {
            // not in lock task or not allowed
        }
    }

    fun isInLockTask(): Boolean {
        val am = activity.getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
        return am.lockTaskModeState != ActivityManager.LOCK_TASK_MODE_NONE
    }

    /** Opens the battery optimisation list (or app details) so the parent
     *  can exempt the app on aggressive skins (REST-03). No permission needed. */
    fun openBatterySettings(): Boolean {
        val intents = listOf(
            Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS),
            Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS)
                .setData(Uri.fromParts("package", activity.packageName, null)),
        )
        for (intent in intents) {
            try {
                activity.startActivity(intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
                return true
            } catch (e: Exception) {
                // try the next one
            }
        }
        return false
    }
}
