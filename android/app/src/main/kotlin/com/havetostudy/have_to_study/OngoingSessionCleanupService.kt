package com.havetostudy.have_to_study

import android.app.Service
import android.content.Intent
import android.os.IBinder

/**
 * Lightweight service used solely to receive [onTaskRemoved] when the user
 * swipes the app away from Android Recents, ensuring the ongoing Pomodoro
 * notification is dismissed when the app process is closed.
 */
class OngoingSessionCleanupService : Service() {
    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int =
        START_NOT_STICKY

    override fun onTaskRemoved(rootIntent: Intent?) {
        OngoingSessionNotificationHelper.cancel(applicationContext)
        stopSelf()
        super.onTaskRemoved(rootIntent)
    }
}
