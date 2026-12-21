package com.havetostudy.have_to_study

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.Rect
import android.graphics.RectF
import android.graphics.Typeface
import android.os.Build
import android.os.SystemClock
import android.view.View
import android.widget.RemoteViews
import io.flutter.FlutterInjector

data class CachedOngoingNotificationParams(
    val isActive: Boolean,
    val title: String,
    val subtitle: String,
    val sessionKey: String,
    val accentColor: Int,
    val subjectColor: Int,
    val iconCodePoint: Int,
    val pausedTimeText: String,
    val countDown: Boolean,
    val isPaused: Boolean,
    val anchorRealtimeMs: Long,
    val savedAtRealtimeMs: Long,
    val anchorWallClockEpochMs: Long,
    val btnPauseText: String,
    val btnResumeText: String,
    val btnBreakText: String,
    val btnFocusText: String,
    val btnSaveText: String,
    val btnResetText: String
)

object OngoingSessionNotificationHelper {
    const val NOTIFICATION_ID = 890
    private const val CHANNEL_ID = "pomodoro_ongoing_custom_channel"
    private const val CHANNEL_NAME = "Sesión en curso"
    private const val CHANNEL_DESC =
        "Notificación permanente en tiempo real mientras hay una sesión activa"
    private const val PREFS_NAME = "hts_ongoing_notif_cache"

    private var materialIconsTypeface: Typeface? = null
    private val badgeBitmapCache = HashMap<String, Bitmap>()

    fun isCachedActive(context: Context): Boolean {
        val prefs = context.applicationContext
            .getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        return prefs.getBoolean("isActive", false)
    }

    fun loadCachedParams(context: Context): CachedOngoingNotificationParams? {
        val prefs = context.applicationContext
            .getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        if (!prefs.getBoolean("isActive", false)) return null
        return CachedOngoingNotificationParams(
            isActive = true,
            title = prefs.getString("title", "") ?: "",
            subtitle = prefs.getString("subtitle", "") ?: "",
            sessionKey = prefs.getString("sessionKey", "focus") ?: "focus",
            accentColor = prefs.getInt("accentColor", 0xFFB74134.toInt()),
            subjectColor = prefs.getInt("subjectColor", 0xFFB74134.toInt()),
            iconCodePoint = prefs.getInt("iconCodePoint", 0),
            pausedTimeText = prefs.getString("pausedTimeText", "00:00") ?: "00:00",
            countDown = prefs.getBoolean("countDown", true),
            isPaused = prefs.getBoolean("isPaused", false),
            anchorRealtimeMs = prefs.getLong("anchorRealtimeMs", 0L),
            savedAtRealtimeMs = prefs.getLong("savedAtRealtimeMs", 0L),
            anchorWallClockEpochMs = prefs.getLong("anchorWallClockEpochMs", 0L),
            btnPauseText = prefs.getString("btnPauseText", "Pausar") ?: "Pausar",
            btnResumeText = prefs.getString("btnResumeText", "Reanudar") ?: "Reanudar",
            btnBreakText = prefs.getString("btnBreakText", "Descanso") ?: "Descanso",
            btnFocusText = prefs.getString("btnFocusText", "Enfoque") ?: "Enfoque",
            btnSaveText = prefs.getString("btnSaveText", "Guardar") ?: "Guardar",
            btnResetText = prefs.getString("btnResetText", "Reiniciar") ?: "Reiniciar"
        )
    }

    private fun saveParamsToCache(context: Context, params: CachedOngoingNotificationParams) {
        val prefs = context.applicationContext
            .getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val editor = prefs.edit()
            .putBoolean("isActive", params.isActive)
            .putString("title", params.title)
            .putString("subtitle", params.subtitle)
            .putString("sessionKey", params.sessionKey)
            .putInt("accentColor", params.accentColor)
            .putInt("subjectColor", params.subjectColor)
            .putInt("iconCodePoint", params.iconCodePoint)
            .putString("pausedTimeText", params.pausedTimeText)
            .putBoolean("countDown", params.countDown)
            .putBoolean("isPaused", params.isPaused)
            .putLong("anchorRealtimeMs", params.anchorRealtimeMs)
            .putLong("savedAtRealtimeMs", params.savedAtRealtimeMs)
            .putLong("anchorWallClockEpochMs", params.anchorWallClockEpochMs)
            .putString("btnPauseText", params.btnPauseText)
            .putString("btnResumeText", params.btnResumeText)
            .putString("btnBreakText", params.btnBreakText)
            .putString("btnFocusText", params.btnFocusText)
            .putString("btnSaveText", params.btnSaveText)
            .putString("btnResetText", params.btnResetText)
        if (!params.isPaused) {
            editor.putBoolean("pausedViaNotification", false)
        }
        editor.apply()
    }

    private fun clearCache(context: Context) {
        val prefs = context.applicationContext
            .getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        prefs.edit()
            .putBoolean("isActive", false)
            .putBoolean("pausedViaNotification", false)
            .commit()
    }

    fun markPausedFromNotification(context: Context) {
        val prefs = context.applicationContext
            .getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        prefs.edit().putBoolean("pausedViaNotification", true).commit()
    }

    fun clearPausedFromNotification(context: Context) {
        val prefs = context.applicationContext
            .getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        if (prefs.getBoolean("pausedViaNotification", false)) {
            prefs.edit().putBoolean("pausedViaNotification", false).apply()
        }
    }

    /**
     * Returns `true` when closing the app should also close the persistent timer notification:
     * i.e. no timer is active, OR the timer is paused and was NOT paused via the notification
     * controls while outside the app.
     */
    fun shouldCloseOnAppClose(context: Context): Boolean {
        val prefs = context.applicationContext
            .getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        if (!prefs.getBoolean("isActive", false)) return true
        val isPaused = prefs.getBoolean("isPaused", false)
        if (!isPaused) return false
        val pausedViaNotif = prefs.getBoolean("pausedViaNotification", false)
        return !pausedViaNotif
    }

    fun handleAppClosed(context: Context): Boolean {
        val appContext = context.applicationContext
        if (!shouldCloseOnAppClose(appContext)) return false
        cancel(appContext)
        HaveToStudyEngineManager.notifyOngoingClosedOnAppExit()
        return true
    }

    private fun getMaterialTypeface(context: Context): Typeface? {
        materialIconsTypeface?.let { return it }
        return try {
            val assetKey = FlutterInjector.instance()
                .flutterLoader()
                .getLookupKeyForAsset("fonts/MaterialIcons-Regular.otf")
            Typeface.createFromAsset(context.assets, assetKey).also {
                materialIconsTypeface = it
            }
        } catch (_: Throwable) {
            null
        }
    }

    private fun renderSubjectBadgeBitmap(
        context: Context,
        iconCodePoint: Int,
        bgColor: Int
    ): Bitmap {
        val cacheKey = "${iconCodePoint}_${bgColor}"
        badgeBitmapCache[cacheKey]?.let {
            if (!it.isRecycled) return it
        }

        val size = 128
        val bitmap = Bitmap.createBitmap(size, size, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)

        val bgPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = bgColor
            style = Paint.Style.FILL
        }
        canvas.drawRoundRect(
            RectF(0f, 0f, size.toFloat(), size.toFloat()),
            34f,
            34f,
            bgPaint
        )

        val typeface = getMaterialTypeface(context)
        if (typeface != null && iconCodePoint > 0) {
            val glyph = String(Character.toChars(iconCodePoint))
            val iconPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
                this.typeface = typeface
                color = Color.WHITE
                textSize = 70f
                textAlign = Paint.Align.LEFT
            }
            val bounds = Rect()
            iconPaint.getTextBounds(glyph, 0, glyph.length, bounds)
            val x = (size - bounds.width()) / 2f - bounds.left
            val y = (size + bounds.height()) / 2f - bounds.bottom
            canvas.drawText(glyph, x, y, iconPaint)
        }

        badgeBitmapCache[cacheKey] = bitmap
        return bitmap
    }

    private fun ensureChannel(manager: NotificationManager) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                CHANNEL_ID,
                CHANNEL_NAME,
                NotificationManager.IMPORTANCE_LOW
            ).apply {
                description = CHANNEL_DESC
                setShowBadge(false)
                enableVibration(false)
                setSound(null, null)
            }
            manager.createNotificationChannel(channel)
        }
    }

    private fun buildActionPendingIntent(
        context: Context,
        requestCode: Int,
        action: String,
        sessionKey: String
    ): PendingIntent {
        val intent = Intent(context, OngoingSessionActionReceiver::class.java).apply {
            this.action = action
            setPackage(context.packageName)
            putExtra(OngoingNotificationBridge.EXTRA_SESSION_KEY, sessionKey)
        }
        return PendingIntent.getBroadcast(
            context,
            requestCode,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
    }

    private fun resolveChronometerBaseRealtime(params: CachedOngoingNotificationParams): Long {
        val nowRealtime = SystemClock.elapsedRealtime()
        if (nowRealtime >= params.savedAtRealtimeMs && params.anchorRealtimeMs > 0L) {
            return params.anchorRealtimeMs
        }
        val nowWall = System.currentTimeMillis()
        if (params.anchorWallClockEpochMs > 0L) {
            return if (params.countDown) {
                val remMs = (params.anchorWallClockEpochMs - nowWall).coerceAtLeast(0L)
                nowRealtime + remMs
            } else {
                val elapMs = (nowWall - params.anchorWallClockEpochMs).coerceAtLeast(0L)
                nowRealtime - elapMs
            }
        }
        return nowRealtime
    }

    private fun populateCommonHeader(
        context: Context,
        views: RemoteViews,
        params: CachedOngoingNotificationParams,
        subjectBitmap: Bitmap
    ) {
        views.setTextViewText(R.id.notif_title, params.title)
        views.setTextViewText(R.id.notif_subtitle, params.subtitle)
        views.setImageViewBitmap(R.id.notif_subject_icon, subjectBitmap)
        views.setViewVisibility(R.id.notif_subject_icon, View.VISIBLE)
        views.setOnClickPendingIntent(
            R.id.btn_close_notif,
            buildActionPendingIntent(
                context,
                107,
                OngoingNotificationBridge.ACTION_CLOSE_NOTIFICATION,
                params.sessionKey
            )
        )

        if (params.isPaused) {
            views.setChronometer(
                R.id.notif_chronometer,
                SystemClock.elapsedRealtime(),
                null,
                false
            )
            views.setViewVisibility(R.id.notif_chronometer, View.GONE)
            views.setTextViewText(R.id.notif_paused_time, params.pausedTimeText)
            views.setViewVisibility(R.id.notif_paused_time, View.VISIBLE)
        } else {
            val baseRealtime = resolveChronometerBaseRealtime(params)
            views.setViewVisibility(R.id.notif_paused_time, View.GONE)
            views.setViewVisibility(R.id.notif_chronometer, View.VISIBLE)
            views.setChronometerCountDown(R.id.notif_chronometer, params.countDown)
            views.setChronometer(R.id.notif_chronometer, baseRealtime, null, true)
        }
    }

    fun buildNotification(
        context: Context,
        params: CachedOngoingNotificationParams
    ): Notification {
        val manager =
            context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        ensureChannel(manager)

        val bitmap = renderSubjectBadgeBitmap(
            context,
            params.iconCodePoint,
            params.subjectColor
        )

        val collapsed = RemoteViews(context.packageName, R.layout.notif_pomodoro_collapsed)
        populateCommonHeader(context, collapsed, params, bitmap)

        val expanded = RemoteViews(context.packageName, R.layout.notif_pomodoro_expanded)
        populateCommonHeader(context, expanded, params, bitmap)

        val primaryBgRes = when (params.sessionKey) {
            "shortBreak" -> R.drawable.bg_notif_btn_short_break
            "longBreak" -> R.drawable.bg_notif_btn_long_break
            "unbounded" -> R.drawable.bg_notif_btn_unbounded
            else -> R.drawable.bg_notif_btn_focus
        }
        expanded.setInt(R.id.btn_pause_resume, "setBackgroundResource", primaryBgRes)
        expanded.setImageViewResource(
            R.id.btn_pause_resume_icon,
            if (params.isPaused) R.drawable.ic_notif_play else R.drawable.ic_notif_pause
        )
        expanded.setTextViewText(
            R.id.btn_pause_resume_label,
            if (params.isPaused) params.btnResumeText else params.btnPauseText
        )
        expanded.setTextViewText(R.id.btn_skip_break_label, params.btnBreakText)
        expanded.setTextViewText(R.id.btn_skip_focus_label, params.btnFocusText)
        expanded.setTextViewText(R.id.btn_save_unbounded_label, params.btnSaveText)
        expanded.setTextViewText(R.id.btn_reset_label, params.btnResetText)
        expanded.setOnClickPendingIntent(
            R.id.btn_pause_resume,
            buildActionPendingIntent(
                context,
                if (params.isPaused) 105 else 101,
                if (params.isPaused) {
                    OngoingNotificationBridge.ACTION_RESUME_SESSION
                } else {
                    OngoingNotificationBridge.ACTION_PAUSE_SESSION
                },
                params.sessionKey
            )
        )

        val skipPendingIntent = buildActionPendingIntent(
            context,
            102,
            OngoingNotificationBridge.ACTION_SKIP_PHASE,
            params.sessionKey
        )
        when (params.sessionKey) {
            "focus" -> {
                expanded.setViewVisibility(R.id.btn_skip_break, View.VISIBLE)
                expanded.setViewVisibility(R.id.btn_skip_focus, View.GONE)
                expanded.setViewVisibility(R.id.btn_save_unbounded, View.GONE)
                expanded.setOnClickPendingIntent(R.id.btn_skip_break, skipPendingIntent)
            }
            "shortBreak", "longBreak" -> {
                expanded.setViewVisibility(R.id.btn_skip_break, View.GONE)
                expanded.setViewVisibility(R.id.btn_skip_focus, View.VISIBLE)
                expanded.setViewVisibility(R.id.btn_save_unbounded, View.GONE)
                expanded.setOnClickPendingIntent(R.id.btn_skip_focus, skipPendingIntent)
            }
            "unbounded" -> {
                expanded.setViewVisibility(R.id.btn_skip_break, View.GONE)
                expanded.setViewVisibility(R.id.btn_skip_focus, View.GONE)
                expanded.setViewVisibility(R.id.btn_save_unbounded, View.VISIBLE)
                expanded.setOnClickPendingIntent(
                    R.id.btn_save_unbounded,
                    buildActionPendingIntent(
                        context,
                        104,
                        OngoingNotificationBridge.ACTION_SAVE_UNBOUNDED,
                        params.sessionKey
                    )
                )
            }
            else -> {
                expanded.setViewVisibility(R.id.btn_skip_break, View.GONE)
                expanded.setViewVisibility(R.id.btn_skip_focus, View.GONE)
                expanded.setViewVisibility(R.id.btn_save_unbounded, View.GONE)
            }
        }

        expanded.setOnClickPendingIntent(
            R.id.btn_reset,
            buildActionPendingIntent(
                context,
                103,
                OngoingNotificationBridge.ACTION_RESET_SESSION,
                params.sessionKey
            )
        )

        val openIntent = Intent(context, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP
        }
        val contentPendingIntent = PendingIntent.getActivity(
            context,
            100,
            openIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        val dismissedPendingIntent = buildActionPendingIntent(
            context,
            106,
            OngoingNotificationBridge.ACTION_NOTIFICATION_DISMISSED,
            params.sessionKey
        )

        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(context, CHANNEL_ID)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(context)
        }

        builder
            .setSmallIcon(R.drawable.ic_notification)
            .setColor(params.accentColor)
            .setStyle(Notification.DecoratedCustomViewStyle())
            .setCustomContentView(collapsed)
            .setCustomBigContentView(expanded)
            // Unique standalone group key keeps the persistent timer notification
            // ungrouped from reminders, Pomodoro completion, and other app alerts.
            .setGroup("hts_ongoing_session_standalone")
            .setOngoing(true)
            .setAutoCancel(false)
            .setOnlyAlertOnce(true)
            .setShowWhen(false)
            .setVisibility(Notification.VISIBILITY_PUBLIC)
            .setCategory(Notification.CATEGORY_PROGRESS)
            .setContentIntent(contentPendingIntent)
            .setDeleteIntent(dismissedPendingIntent)

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            builder.setGroupAlertBehavior(Notification.GROUP_ALERT_ALL)
        }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            builder.setForegroundServiceBehavior(Notification.FOREGROUND_SERVICE_IMMEDIATE)
        }

        return builder.build()
    }

    fun show(
        context: Context,
        title: String,
        subtitle: String,
        sessionKey: String,
        accentColor: Int,
        subjectColor: Int,
        iconCodePoint: Int,
        seconds: Int,
        exactMilliseconds: Long? = null,
        pausedTimeText: String,
        countDown: Boolean,
        isPaused: Boolean,
        btnPauseText: String = "Pausar",
        btnResumeText: String = "Reanudar",
        btnBreakText: String = "Descanso",
        btnFocusText: String = "Enfoque",
        btnSaveText: String = "Guardar",
        btnResetText: String = "Reiniciar"
    ) {
        val appContext = context.applicationContext
        val nowRealtime = SystemClock.elapsedRealtime()
        val nowWall = System.currentTimeMillis()
        val safeSeconds = if (seconds < 0) 0 else seconds
        val effectiveMs = if (exactMilliseconds != null && exactMilliseconds >= 0L) {
            exactMilliseconds
        } else {
            safeSeconds * 1000L
        }

        val anchorRealtimeMs = if (isPaused) {
            0L
        } else if (countDown) {
            nowRealtime + effectiveMs
        } else {
            nowRealtime - effectiveMs
        }

        val anchorWallClockEpochMs = if (isPaused) {
            0L
        } else if (countDown) {
            nowWall + effectiveMs
        } else {
            nowWall - effectiveMs
        }

        val params = CachedOngoingNotificationParams(
            isActive = true,
            title = title,
            subtitle = subtitle,
            sessionKey = sessionKey,
            accentColor = accentColor,
            subjectColor = subjectColor,
            iconCodePoint = iconCodePoint,
            pausedTimeText = pausedTimeText,
            countDown = countDown,
            isPaused = isPaused,
            anchorRealtimeMs = anchorRealtimeMs,
            savedAtRealtimeMs = nowRealtime,
            anchorWallClockEpochMs = anchorWallClockEpochMs,
            btnPauseText = btnPauseText,
            btnResumeText = btnResumeText,
            btnBreakText = btnBreakText,
            btnFocusText = btnFocusText,
            btnSaveText = btnSaveText,
            btnResetText = btnResetText
        )

        saveParamsToCache(appContext, params)

        val manager =
            appContext.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        val notification = buildNotification(appContext, params)
        manager.notify(NOTIFICATION_ID, notification)
        OngoingSessionForegroundService.startOrUpdate(appContext)
    }

    fun cancel(context: Context) {
        val appContext = context.applicationContext
        clearCache(appContext)
        OngoingSessionForegroundService.stop(appContext)
        val manager =
            appContext.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        manager.cancel(NOTIFICATION_ID)
    }
}
