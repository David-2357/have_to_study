package com.havetostudy.have_to_study

import android.content.Intent
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private fun ensureCleanupService() {
        try {
            startService(Intent(applicationContext, OngoingSessionCleanupService::class.java))
        } catch (_: Throwable) {
            // Ignore if background-start restrictions prevent starting here.
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        ensureCleanupService()
    }
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        val channel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            OngoingNotificationBridge.CHANNEL_NAME
        )
        OngoingNotificationBridge.methodChannel = channel

        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "showOngoing" -> {
                    val args = call.arguments as? Map<*, *>
                    if (args == null) {
                        result.error("INVALID_ARGS", "Arguments missing", null)
                        return@setMethodCallHandler
                    }
                    val title = args["title"] as? String ?: ""
                    val subtitle = args["subtitle"] as? String ?: ""
                    val sessionKey = args["sessionKey"] as? String ?: "focus"
                    val accentColor = (args["accentColor"] as? Number)?.toInt() ?: 0xFFB74134.toInt()
                    val subjectColor = (args["subjectColor"] as? Number)?.toInt() ?: accentColor
                    val iconCodePoint = (args["iconCodePoint"] as? Number)?.toInt() ?: 0
                    val seconds = (args["seconds"] as? Number)?.toInt() ?: 0
                    val pausedTimeText = args["pausedTimeText"] as? String ?: "00:00"
                    val countDown = args["countDown"] as? Boolean ?: true
                    val isPaused = args["isPaused"] as? Boolean ?: false
                    val btnPauseText = args["btnPauseText"] as? String ?: "Pausar"
                    val btnResumeText = args["btnResumeText"] as? String ?: "Reanudar"
                    val btnBreakText = args["btnBreakText"] as? String ?: "Descanso"
                    val btnFocusText = args["btnFocusText"] as? String ?: "Enfoque"
                    val btnSaveText = args["btnSaveText"] as? String ?: "Guardar"
                    val btnResetText = args["btnResetText"] as? String ?: "Reiniciar"

                    ensureCleanupService()
                    OngoingSessionNotificationHelper.show(
                        context = applicationContext,
                        title = title,
                        subtitle = subtitle,
                        sessionKey = sessionKey,
                        accentColor = accentColor,
                        subjectColor = subjectColor,
                        iconCodePoint = iconCodePoint,
                        seconds = seconds,
                        pausedTimeText = pausedTimeText,
                        countDown = countDown,
                        isPaused = isPaused,
                        btnPauseText = btnPauseText,
                        btnResumeText = btnResumeText,
                        btnBreakText = btnBreakText,
                        btnFocusText = btnFocusText,
                        btnSaveText = btnSaveText,
                        btnResetText = btnResetText
                    )
                    result.success(null)
                }
                "cancelOngoing" -> {
                    OngoingSessionNotificationHelper.cancel(applicationContext)
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        OngoingNotificationBridge.methodChannel = null
        if (isFinishing) {
            OngoingSessionNotificationHelper.cancel(applicationContext)
        }
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
