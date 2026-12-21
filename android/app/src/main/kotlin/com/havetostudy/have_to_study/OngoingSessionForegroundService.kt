package com.havetostudy.have_to_study

import android.app.Notification
import android.app.NotificationManager
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.IBinder
import android.os.PowerManager

/**
 * Foreground service backing the persistent timer notification (ID 890).
 *
 * Keeps the notification and timer alive when the user closes/swipes the app
 * away from Recents (`android:stopWithTask="false"`), holds a CPU wake lock
 * only while a timer is actively running (releasing it immediately when paused),
 * and ensures the shared [FlutterEngine] remains responsive to notification
 * control actions without opening the UI.
 */
class OngoingSessionForegroundService : Service() {
    companion object {
        private const val ACTION_START_OR_UPDATE =
            "com.havetostudy.have_to_study.ONGOING_SESSION_START_OR_UPDATE"
        private const val ACTION_STOP =
            "com.havetostudy.have_to_study.ONGOING_SESSION_STOP"
        private const val MAX_WAKELOCK_MS = 4L * 60L * 60L * 1000L

        fun startOrUpdate(context: Context) {
            val appContext = context.applicationContext
            val intent = Intent(appContext, OngoingSessionForegroundService::class.java).apply {
                action = ACTION_START_OR_UPDATE
            }
            try {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                    appContext.startForegroundService(intent)
                } else {
                    appContext.startService(intent)
                }
            } catch (_: Throwable) {
                // Fallback: post/update notification directly if background FGS start is restricted
                val params = OngoingSessionNotificationHelper.loadCachedParams(appContext)
                if (params != null && params.isActive) {
                    val manager =
                        appContext.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
                    val notification =
                        OngoingSessionNotificationHelper.buildNotification(appContext, params)
                    manager.notify(OngoingSessionNotificationHelper.NOTIFICATION_ID, notification)
                }
            }
        }

        fun stop(context: Context) {
            val appContext = context.applicationContext
            try {
                appContext.stopService(
                    Intent(appContext, OngoingSessionForegroundService::class.java)
                )
            } catch (_: Throwable) {}
        }
    }

    private var wakeLock: PowerManager.WakeLock? = null

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent?.action == ACTION_STOP) {
            stopForegroundAndCleanup()
            return START_NOT_STICKY
        }

        val params = OngoingSessionNotificationHelper.loadCachedParams(applicationContext)
        if (params == null || !params.isActive) {
            stopForegroundAndCleanup()
            return START_NOT_STICKY
        }

        val notification =
            OngoingSessionNotificationHelper.buildNotification(applicationContext, params)
        promoteToForeground(notification)

        if (!params.isPaused) {
            acquireCpuWakeLock()
        } else {
            releaseCpuWakeLock()
        }

        // If Android restarted the service sticky after process eviction, ensure Dart is warm.
        if (intent == null) {
            try {
                HaveToStudyEngineManager.ensureEngineStarted(applicationContext)
            } catch (_: Throwable) {}
        }

        return START_STICKY
    }

    private fun promoteToForeground(notification: Notification) {
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
                startForeground(
                    OngoingSessionNotificationHelper.NOTIFICATION_ID,
                    notification,
                    ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE
                )
            } else {
                startForeground(
                    OngoingSessionNotificationHelper.NOTIFICATION_ID,
                    notification
                )
            }
        } catch (_: Throwable) {
            try {
                startForeground(
                    OngoingSessionNotificationHelper.NOTIFICATION_ID,
                    notification
                )
            } catch (_: Throwable) {
                val manager =
                    getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
                manager.notify(OngoingSessionNotificationHelper.NOTIFICATION_ID, notification)
            }
        }
    }

    private fun acquireCpuWakeLock() {
        try {
            if (wakeLock == null) {
                val pm =
                    applicationContext.getSystemService(Context.POWER_SERVICE) as? PowerManager
                wakeLock = pm?.newWakeLock(
                    PowerManager.PARTIAL_WAKE_LOCK,
                    "HaveToStudy::OngoingTimerCpuLock"
                )?.apply {
                    setReferenceCounted(false)
                }
            }
            wakeLock?.acquire(MAX_WAKELOCK_MS)
        } catch (_: Throwable) {}
    }

    private fun releaseCpuWakeLock() {
        try {
            if (wakeLock?.isHeld == true) {
                wakeLock?.release()
            }
        } catch (_: Throwable) {}
    }

    private fun stopForegroundAndCleanup() {
        releaseCpuWakeLock()
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                stopForeground(STOP_FOREGROUND_REMOVE)
            } else {
                @Suppress("DEPRECATION")
                stopForeground(true)
            }
        } catch (_: Throwable) {}
        stopSelf()
    }

    override fun onTaskRemoved(rootIntent: Intent?) {
        if (OngoingSessionNotificationHelper.handleAppClosed(applicationContext)) {
            stopForegroundAndCleanup()
            super.onTaskRemoved(rootIntent)
            return
        }
        val params = OngoingSessionNotificationHelper.loadCachedParams(applicationContext)
        if (params != null && params.isActive) {
            val notification =
                OngoingSessionNotificationHelper.buildNotification(applicationContext, params)
            promoteToForeground(notification)
            if (!params.isPaused) {
                acquireCpuWakeLock()
            } else {
                releaseCpuWakeLock()
            }
            try {
                HaveToStudyEngineManager.ensureEngineStarted(applicationContext)
            } catch (_: Throwable) {}
        }
        super.onTaskRemoved(rootIntent)
    }

    override fun onDestroy() {
        releaseCpuWakeLock()
        wakeLock = null
        super.onDestroy()
    }
}
