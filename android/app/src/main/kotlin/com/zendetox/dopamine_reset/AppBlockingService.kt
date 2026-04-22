package com.zendetox.dopamine_reset

import android.accessibilityservice.AccessibilityService
import android.accessibilityservice.AccessibilityServiceInfo
import android.app.usage.UsageStatsManager
import android.content.Context
import android.content.Intent
import android.graphics.PixelFormat
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.view.Gravity
import android.view.LayoutInflater
import android.view.View
import android.view.WindowManager
import android.view.accessibility.AccessibilityEvent
import android.widget.TextView
import com.zendetox.dopamine_reset.BlockingOverlayView

class AppBlockingService : AccessibilityService() {

    private var windowManager: WindowManager? = null
    private var overlayView: View? = null
    private var blockedPackages: Set<String> = emptySet()
    private var isOverlayShown = false
    private val handler = Handler(Looper.getMainLooper())

    companion object {
        var instance: AppBlockingService? = null
        private const val PREFS_NAME = "blocked_apps"
        private const val PREFS_KEY = "packages"

        fun updateBlockedApps(context: Context, packages: Set<String>) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            prefs.edit().putStringSet(PREFS_KEY, packages).apply()
            instance?.reloadBlockedApps()
        }

        fun getBlockedApps(context: Context): Set<String> {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            return prefs.getStringSet(PREFS_KEY, emptySet()) ?: emptySet()
        }
    }

    override fun onCreate() {
        super.onCreate()
        instance = this
        windowManager = getSystemService(Context.WINDOW_SERVICE) as WindowManager
        reloadBlockedApps()
    }

    override fun onDestroy() {
        super.onDestroy()
        instance = null
        dismissOverlay()
    }

    fun reloadBlockedApps() {
        blockedPackages = getBlockedApps(this)
    }

    override fun onServiceConnected() {
        val info = AccessibilityServiceInfo().apply {
            eventTypes = AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED or
                    AccessibilityEvent.TYPE_WINDOW_CONTENT_CHANGED
            feedbackType = AccessibilityServiceInfo.FEEDBACK_GENERIC
            notificationTimeout = 100
            flags = AccessibilityServiceInfo.FLAG_INCLUDE_NOT_IMPORTANT_VIEWS
        }
        serviceInfo = info
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        event ?: return
        if (event.eventType != AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED) return

        val packageName = event.packageName?.toString() ?: return

        // Ignore our own app
        if (packageName == applicationContext.packageName) {
            dismissOverlay()
            return
        }

        if (blockedPackages.contains(packageName)) {
            showBlockingOverlay(packageName)
        } else {
            dismissOverlay()
        }
    }

    private fun showBlockingOverlay(blockedPackage: String) {
        if (isOverlayShown) return

        handler.post {
            try {
                val params = WindowManager.LayoutParams(
                    WindowManager.LayoutParams.MATCH_PARENT,
                    WindowManager.LayoutParams.MATCH_PARENT,
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O)
                        WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
                    else
                        @Suppress("DEPRECATION")
                        WindowManager.LayoutParams.TYPE_SYSTEM_ALERT,
                    WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                            WindowManager.LayoutParams.FLAG_NOT_TOUCH_MODAL or
                            WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN,
                    PixelFormat.TRANSLUCENT
                ).apply {
                    gravity = Gravity.TOP or Gravity.START
                }

                val view = BlockingOverlayView(this, blockedPackage) {
                    // "Go back" button tapped
                    dismissOverlay()
                    performGlobalAction(GLOBAL_ACTION_BACK)
                }

                windowManager?.addView(view, params)
                overlayView = view
                isOverlayShown = true
            } catch (e: Exception) {
                e.printStackTrace()
            }
        }
    }

    fun dismissOverlay() {
        if (!isOverlayShown) return
        handler.post {
            try {
                overlayView?.let { windowManager?.removeView(it) }
            } catch (_: Exception) { }
            overlayView = null
            isOverlayShown = false
        }
    }

    override fun onInterrupt() {}
}
