package com.havetostudy.have_to_study

import android.content.Context
import android.content.Intent
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    override fun provideFlutterEngine(context: Context): FlutterEngine {
        return HaveToStudyEngineManager.ensureEngineStarted(applicationContext)
    }

    override fun shouldDestroyEngineWithHost(): Boolean {
        return false
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        handleReminderOpenIntent(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        handleReminderOpenIntent(intent)
    }

    override fun onResume() {
        super.onResume()
        OngoingSessionNotificationHelper.clearPausedFromNotification(applicationContext)
    }

    override fun onUserInteraction() {
        super.onUserInteraction()
        OngoingSessionNotificationHelper.clearPausedFromNotification(applicationContext)
    }

    override fun onDestroy() {
        if (isFinishing && !isChangingConfigurations) {
            OngoingSessionNotificationHelper.handleAppClosed(applicationContext)
        }
        super.onDestroy()
    }

    private fun handleReminderOpenIntent(intent: Intent?) {
        val reminderNotifId =
            intent?.getIntExtra(ReminderNotificationHelper.EXTRA_DISMISS_ON_OPEN_ID, -1) ?: -1
        if (reminderNotifId >= 0) {
            intent?.removeExtra(ReminderNotificationHelper.EXTRA_DISMISS_ON_OPEN_ID)
            ReminderNotificationHelper.dismissDisplayedReminder(applicationContext, reminderNotifId)
        }
    }
}
