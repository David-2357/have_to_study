package com.havetostudy.have_to_study

import android.content.Context
import android.os.Handler
import android.os.Looper
import io.flutter.FlutterInjector
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.FlutterEngineCache
import io.flutter.embedding.engine.dart.DartExecutor
import io.flutter.plugin.common.MethodChannel

/**
 * Manages a single shared [FlutterEngine] bound to the application context so
 * timers, SQLite state, alarms, and persistent notification actions continue
 * running seamlessly even after [MainActivity] is closed or swiped from Recents.
 */
object HaveToStudyEngineManager {
    const val ENGINE_ID = "hts_shared_engine"

    private val mainHandler = Handler(Looper.getMainLooper())
    private var sharedEngine: FlutterEngine? = null

    @Volatile
    private var isDartReady: Boolean = false
    private val pendingOngoingActions = ArrayList<String>()

    @Synchronized
    fun ensureEngineStarted(context: Context): FlutterEngine {
        val appContext = context.applicationContext
        sharedEngine?.let { return it }
        FlutterEngineCache.getInstance().get(ENGINE_ID)?.let {
            sharedEngine = it
            return it
        }

        val loader = FlutterInjector.instance().flutterLoader()
        if (!loader.initialized()) {
            loader.startInitialization(appContext)
            loader.ensureInitializationComplete(appContext, null)
        }

        isDartReady = false
        val engine = FlutterEngine(appContext)
        bindMethodChannels(appContext, engine)
        engine.dartExecutor.executeDartEntrypoint(
            DartExecutor.DartEntrypoint.createDefault()
        )

        FlutterEngineCache.getInstance().put(ENGINE_ID, engine)
        sharedEngine = engine
        return engine
    }

    private fun bindMethodChannels(appContext: Context, engine: FlutterEngine) {
        val ongoingChannel = MethodChannel(
            engine.dartExecutor.binaryMessenger,
            OngoingNotificationBridge.CHANNEL_NAME
        )
        OngoingNotificationBridge.methodChannel = ongoingChannel

        ongoingChannel.setMethodCallHandler { call, result ->
            when (call.method) {
                "notifyDartReady" -> {
                    isDartReady = true
                    flushPendingOngoingActions()
                    result.success(null)
                }
                "showOngoing" -> {
                    val args = call.arguments as? Map<*, *>
                    if (args == null) {
                        result.error("INVALID_ARGS", "Arguments missing", null)
                        return@setMethodCallHandler
                    }
                    val title = args["title"] as? String ?: ""
                    val subtitle = args["subtitle"] as? String ?: ""
                    val sessionKey = args["sessionKey"] as? String ?: "focus"
                    val accentColor =
                        (args["accentColor"] as? Number)?.toInt() ?: 0xFFB74134.toInt()
                    val subjectColor =
                        (args["subjectColor"] as? Number)?.toInt() ?: accentColor
                    val iconCodePoint = (args["iconCodePoint"] as? Number)?.toInt() ?: 0
                    val seconds = (args["seconds"] as? Number)?.toInt() ?: 0
                    val exactMilliseconds =
                        (args["exactMilliseconds"] as? Number)?.toLong()
                    val pausedTimeText = args["pausedTimeText"] as? String ?: "00:00"
                    val countDown = args["countDown"] as? Boolean ?: true
                    val isPaused = args["isPaused"] as? Boolean ?: false
                    val btnPauseText = args["btnPauseText"] as? String ?: "Pausar"
                    val btnResumeText = args["btnResumeText"] as? String ?: "Reanudar"
                    val btnBreakText = args["btnBreakText"] as? String ?: "Descanso"
                    val btnFocusText = args["btnFocusText"] as? String ?: "Enfoque"
                    val btnSaveText = args["btnSaveText"] as? String ?: "Guardar"
                    val btnResetText = args["btnResetText"] as? String ?: "Reiniciar"

                    OngoingSessionNotificationHelper.show(
                        context = appContext,
                        title = title,
                        subtitle = subtitle,
                        sessionKey = sessionKey,
                        accentColor = accentColor,
                        subjectColor = subjectColor,
                        iconCodePoint = iconCodePoint,
                        seconds = seconds,
                        exactMilliseconds = exactMilliseconds,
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
                    OngoingSessionNotificationHelper.cancel(appContext)
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }

        val localCastChannel = MethodChannel(
            engine.dartExecutor.binaryMessenger,
            LocalCastServiceBridge.CHANNEL_NAME
        )
        LocalCastServiceBridge.methodChannel = localCastChannel
        localCastChannel.setMethodCallHandler { call, result ->
            when (call.method) {
                "startOrUpdateService" -> {
                    val args = call.arguments as? Map<*, *>
                    val title = args?.get("title") as? String ?: "Local Cast"
                    val body = args?.get("body") as? String ?: ""
                    val stopLabel = args?.get("stopLabel") as? String ?: "Stop"
                    LocalCastForegroundService.startOrUpdate(
                        context = appContext,
                        title = title,
                        body = body,
                        stopLabel = stopLabel
                    )
                    result.success(null)
                }
                "stopService" -> {
                    LocalCastForegroundService.stop(appContext)
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    fun dispatchOrQueueOngoingAction(context: Context, payload: String) {
        val appContext = context.applicationContext
        val runnable = Runnable {
            ensureEngineStarted(appContext)
            val channel = OngoingNotificationBridge.methodChannel
            if (isDartReady && channel != null) {
                channel.invokeMethod("onNotificationAction", payload)
            } else {
                synchronized(pendingOngoingActions) {
                    pendingOngoingActions.add(payload)
                }
                if (OngoingSessionNotificationHelper.isCachedActive(appContext)) {
                    OngoingSessionForegroundService.startOrUpdate(appContext)
                }
            }
        }
        if (Looper.myLooper() == Looper.getMainLooper()) {
            runnable.run()
        } else {
            mainHandler.post(runnable)
        }
    }

    private fun flushPendingOngoingActions() {
        val toDispatch: List<String>
        synchronized(pendingOngoingActions) {
            if (pendingOngoingActions.isEmpty()) return
            toDispatch = ArrayList(pendingOngoingActions)
            pendingOngoingActions.clear()
        }
        mainHandler.post {
            val channel = OngoingNotificationBridge.methodChannel ?: return@post
            for (payload in toDispatch) {
                channel.invokeMethod("onNotificationAction", payload)
            }
        }
    }
}
