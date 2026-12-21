package com.havetostudy.have_to_study

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.net.wifi.WifiManager
import android.os.Build
import android.os.IBinder
import android.os.PowerManager
import io.flutter.plugin.common.MethodChannel

object LocalCastServiceBridge {
    const val CHANNEL_NAME = "com.havetostudy.have_to_study/local_cast_service"
    var methodChannel: MethodChannel? = null
}

/**
 * Foreground service that keeps the Dart isolate CPU and Wi-Fi radio awake
 * while Local Cast is hosting a local LAN session, ensuring bidirectional
 * HTTP/WebSocket sync continues reliably in the background or with screen off.
 */
class LocalCastForegroundService : Service() {
    companion object {
        private const val NOTIFICATION_ID = 891
        private const val CHANNEL_ID = "local_cast_foreground_channel"
        private const val CHANNEL_NAME_DEFAULT = "Local Cast"
        private const val ACTION_START_OR_UPDATE =
            "com.havetostudy.have_to_study.LOCAL_CAST_START_OR_UPDATE"
        private const val ACTION_STOP =
            "com.havetostudy.have_to_study.LOCAL_CAST_STOP"
        private const val ACTION_USER_STOP =
            "com.havetostudy.have_to_study.LOCAL_CAST_USER_STOP"

        private const val EXTRA_TITLE = "extra_title"
        private const val EXTRA_BODY = "extra_body"
        private const val EXTRA_STOP_LABEL = "extra_stop_label"

        fun startOrUpdate(
            context: Context,
            title: String,
            body: String,
            stopLabel: String
        ) {
            val intent = Intent(context, LocalCastForegroundService::class.java).apply {
                action = ACTION_START_OR_UPDATE
                putExtra(EXTRA_TITLE, title)
                putExtra(EXTRA_BODY, body)
                putExtra(EXTRA_STOP_LABEL, stopLabel)
            }
            try {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                    context.startForegroundService(intent)
                } else {
                    context.startService(intent)
                }
            } catch (_: Throwable) {
                // Ignore if OS restricts start during transient lifecycle transition.
            }
        }

        fun stop(context: Context) {
            try {
                context.stopService(Intent(context, LocalCastForegroundService::class.java))
            } catch (_: Throwable) {}
        }
    }

    private var wakeLock: PowerManager.WakeLock? = null
    private var wifiLock: WifiManager.WifiLock? = null

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        when (intent?.action) {
            ACTION_USER_STOP -> {
                try {
                    LocalCastServiceBridge.methodChannel?.invokeMethod("onStopRequested", null)
                } catch (_: Throwable) {}
                stopForegroundAndCleanup()
                return START_NOT_STICKY
            }
            ACTION_STOP -> {
                stopForegroundAndCleanup()
                return START_NOT_STICKY
            }
            else -> {
                val title = intent?.getStringExtra(EXTRA_TITLE) ?: "Local Cast"
                val body = intent?.getStringExtra(EXTRA_BODY) ?: ""
                val stopLabel = intent?.getStringExtra(EXTRA_STOP_LABEL) ?: "Stop"

                val notification = buildNotification(title, body, stopLabel)
                promoteToForeground(notification)
                acquireKeepAliveLocks()
                return START_STICKY
            }
        }
    }

    private fun promoteToForeground(notification: Notification) {
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                startForeground(
                    NOTIFICATION_ID,
                    notification,
                    ServiceInfo.FOREGROUND_SERVICE_TYPE_CONNECTED_DEVICE
                )
            } else {
                startForeground(NOTIFICATION_ID, notification)
            }
        } catch (_: Throwable) {
            try {
                startForeground(NOTIFICATION_ID, notification)
            } catch (_: Throwable) {}
        }
    }

    @Suppress("DEPRECATION")
    private fun acquireKeepAliveLocks() {
        try {
            if (wakeLock == null) {
                val pm = applicationContext.getSystemService(Context.POWER_SERVICE) as? PowerManager
                wakeLock = pm?.newWakeLock(
                    PowerManager.PARTIAL_WAKE_LOCK,
                    "HaveToStudy::LocalCastCpuLock"
                )?.apply {
                    setReferenceCounted(false)
                }
            }
            if (wakeLock?.isHeld == false) {
                wakeLock?.acquire()
            }
        } catch (_: Throwable) {}

        try {
            if (wifiLock == null) {
                val wm = applicationContext.getSystemService(Context.WIFI_SERVICE) as? WifiManager
                val mode = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                    WifiManager.WIFI_MODE_FULL_LOW_LATENCY
                } else {
                    WifiManager.WIFI_MODE_FULL_HIGH_PERF
                }
                wifiLock = wm?.createWifiLock(mode, "HaveToStudy::LocalCastWifiLock")?.apply {
                    setReferenceCounted(false)
                }
            }
            if (wifiLock?.isHeld == false) {
                wifiLock?.acquire()
            }
        } catch (_: Throwable) {}
    }

    private fun releaseKeepAliveLocks() {
        try {
            if (wakeLock?.isHeld == true) {
                wakeLock?.release()
            }
        } catch (_: Throwable) {}
        wakeLock = null

        try {
            if (wifiLock?.isHeld == true) {
                wifiLock?.release()
            }
        } catch (_: Throwable) {}
        wifiLock = null
    }

    private fun ensureChannel(manager: NotificationManager) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                CHANNEL_ID,
                CHANNEL_NAME_DEFAULT,
                NotificationManager.IMPORTANCE_LOW
            ).apply {
                setShowBadge(false)
                enableVibration(false)
                setSound(null, null)
            }
            manager.createNotificationChannel(channel)
        }
    }

    private fun buildNotification(
        title: String,
        body: String,
        stopLabel: String
    ): Notification {
        val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        ensureChannel(manager)

        val openAppIntent = Intent(this, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP
        }
        val contentPending = PendingIntent.getActivity(
            this,
            8910,
            openAppIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        val stopIntent = Intent(this, LocalCastForegroundService::class.java).apply {
            action = ACTION_USER_STOP
        }
        val stopPending = PendingIntent.getService(
            this,
            8911,
            stopIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(this, CHANNEL_ID)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(this)
        }

        val stopAction = Notification.Action.Builder(
            null,
            stopLabel,
            stopPending
        ).build()

        builder
            .setSmallIcon(R.mipmap.ic_launcher)
            .setContentTitle(title)
            .setContentText(body)
            .setContentIntent(contentPending)
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .setCategory(Notification.CATEGORY_SERVICE)
            .setVisibility(Notification.VISIBILITY_PUBLIC)
            .addAction(stopAction)

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            builder.setForegroundServiceBehavior(Notification.FOREGROUND_SERVICE_IMMEDIATE)
        }

        return builder.build()
    }

    private fun stopForegroundAndCleanup() {
        releaseKeepAliveLocks()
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
        stopForegroundAndCleanup()
        super.onTaskRemoved(rootIntent)
    }

    override fun onDestroy() {
        releaseKeepAliveLocks()
        super.onDestroy()
    }
}
