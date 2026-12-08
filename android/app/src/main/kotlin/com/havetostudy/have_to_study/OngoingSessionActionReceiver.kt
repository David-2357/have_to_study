package com.havetostudy.have_to_study

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.MethodChannel

object OngoingNotificationBridge {
    const val CHANNEL_NAME = "com.havetostudy.have_to_study/ongoing_notification"
    const val ACTION_PAUSE_SESSION = "com.havetostudy.have_to_study.ACTION_PAUSE_SESSION"
    const val ACTION_RESUME_SESSION = "com.havetostudy.have_to_study.ACTION_RESUME_SESSION"
    const val ACTION_SKIP_PHASE = "com.havetostudy.have_to_study.ACTION_SKIP_PHASE"
    const val ACTION_SAVE_UNBOUNDED = "com.havetostudy.have_to_study.ACTION_SAVE_UNBOUNDED"
    const val ACTION_RESET_SESSION = "com.havetostudy.have_to_study.ACTION_RESET_SESSION"
    const val EXTRA_SESSION_KEY = "session_key"

    @Volatile
    var methodChannel: MethodChannel? = null

    private val mainHandler = Handler(Looper.getMainLooper())

    fun dispatchAction(payload: String) {
        mainHandler.post {
            methodChannel?.invokeMethod("onNotificationAction", payload)
        }
    }
}

class OngoingSessionActionReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent?) {
        val mapped = when (intent?.action) {
            OngoingNotificationBridge.ACTION_PAUSE_SESSION -> "pause"
            OngoingNotificationBridge.ACTION_RESUME_SESSION -> "resume"
            OngoingNotificationBridge.ACTION_SKIP_PHASE -> "skip_phase"
            OngoingNotificationBridge.ACTION_SAVE_UNBOUNDED -> "save_unbounded"
            OngoingNotificationBridge.ACTION_RESET_SESSION -> "reset"
            else -> null
        } ?: return

        val channel = OngoingNotificationBridge.methodChannel
        if (channel == null) {
            OngoingSessionNotificationHelper.cancel(context.applicationContext)
            return
        }
        val sessionKey = intent?.getStringExtra(OngoingNotificationBridge.EXTRA_SESSION_KEY)
        val payload = if (!sessionKey.isNullOrEmpty()) "$mapped|$sessionKey" else mapped
        OngoingNotificationBridge.dispatchAction(payload)
    }
}
