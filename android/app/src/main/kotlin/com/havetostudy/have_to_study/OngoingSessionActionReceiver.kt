package com.havetostudy.have_to_study

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import io.flutter.plugin.common.MethodChannel

object OngoingNotificationBridge {
    const val CHANNEL_NAME = "com.havetostudy.have_to_study/ongoing_notification"
    const val ACTION_PAUSE_SESSION = "com.havetostudy.have_to_study.ACTION_PAUSE_SESSION"
    const val ACTION_RESUME_SESSION = "com.havetostudy.have_to_study.ACTION_RESUME_SESSION"
    const val ACTION_SKIP_PHASE = "com.havetostudy.have_to_study.ACTION_SKIP_PHASE"
    const val ACTION_SAVE_UNBOUNDED = "com.havetostudy.have_to_study.ACTION_SAVE_UNBOUNDED"
    const val ACTION_RESET_SESSION = "com.havetostudy.have_to_study.ACTION_RESET_SESSION"
    const val ACTION_CLOSE_NOTIFICATION =
        "com.havetostudy.have_to_study.ACTION_CLOSE_NOTIFICATION"
    const val ACTION_NOTIFICATION_DISMISSED =
        "com.havetostudy.have_to_study.ACTION_NOTIFICATION_DISMISSED"
    const val EXTRA_SESSION_KEY = "session_key"

    @Volatile
    var methodChannel: MethodChannel? = null
}

class OngoingSessionActionReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent?) {
        val appContext = context.applicationContext
        if (intent?.action == OngoingNotificationBridge.ACTION_NOTIFICATION_DISMISSED) {
            if (OngoingSessionNotificationHelper.isCachedActive(appContext)) {
                OngoingSessionForegroundService.startOrUpdate(appContext)
                HaveToStudyEngineManager.dispatchOrQueueOngoingAction(
                    appContext,
                    "refresh_ongoing"
                )
            }
            return
        }

        if (intent?.action == OngoingNotificationBridge.ACTION_CLOSE_NOTIFICATION) {
            val sessionKey = intent.getStringExtra(OngoingNotificationBridge.EXTRA_SESSION_KEY)
            OngoingSessionNotificationHelper.cancel(appContext)
            val payload =
                if (!sessionKey.isNullOrEmpty()) "close_ongoing|$sessionKey" else "close_ongoing"
            HaveToStudyEngineManager.dispatchOrQueueOngoingAction(appContext, payload)
            return
        }

        val mapped = when (intent?.action) {
            OngoingNotificationBridge.ACTION_PAUSE_SESSION -> {
                OngoingSessionNotificationHelper.markPausedFromNotification(appContext)
                "pause"
            }
            OngoingNotificationBridge.ACTION_RESUME_SESSION -> {
                OngoingSessionNotificationHelper.clearPausedFromNotification(appContext)
                "resume"
            }
            OngoingNotificationBridge.ACTION_SKIP_PHASE -> "skip_phase"
            OngoingNotificationBridge.ACTION_SAVE_UNBOUNDED -> "save_unbounded"
            OngoingNotificationBridge.ACTION_RESET_SESSION -> "reset"
            else -> null
        } ?: return

        val sessionKey = intent?.getStringExtra(OngoingNotificationBridge.EXTRA_SESSION_KEY)
        val payload = if (!sessionKey.isNullOrEmpty()) "$mapped|$sessionKey" else mapped
        HaveToStudyEngineManager.dispatchOrQueueOngoingAction(appContext, payload)
    }
}
