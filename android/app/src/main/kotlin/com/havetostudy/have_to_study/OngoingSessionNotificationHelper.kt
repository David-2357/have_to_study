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

object OngoingSessionNotificationHelper {
    private const val NOTIFICATION_ID = 890
    private const val CHANNEL_ID = "pomodoro_ongoing_custom_channel"
    private const val CHANNEL_NAME = "Sesión en curso"
    private const val CHANNEL_DESC =
        "Notificación permanente en tiempo real mientras hay una sesión activa"

    private var materialIconsTypeface: Typeface? = null
    private val badgeBitmapCache = HashMap<String, Bitmap>()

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

    private fun ensureChannel(context: Context, manager: NotificationManager) {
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

    private fun populateCommonHeader(
        views: RemoteViews,
        title: String,
        subtitle: String,
        subjectBitmap: Bitmap,
        seconds: Int,
        pausedTimeText: String,
        countDown: Boolean,
        isPaused: Boolean
    ) {
        views.setTextViewText(R.id.notif_title, title)
        views.setTextViewText(R.id.notif_subtitle, subtitle)
        views.setImageViewBitmap(R.id.notif_subject_icon, subjectBitmap)
        views.setViewVisibility(R.id.notif_subject_icon, View.VISIBLE)

        if (isPaused) {
            views.setChronometer(R.id.notif_chronometer, SystemClock.elapsedRealtime(), null, false)
            views.setViewVisibility(R.id.notif_chronometer, View.GONE)
            views.setTextViewText(R.id.notif_paused_time, pausedTimeText)
            views.setViewVisibility(R.id.notif_paused_time, View.VISIBLE)
        } else {
            val nowRealtime = SystemClock.elapsedRealtime()
            val safeSeconds = if (seconds < 0) 0 else seconds
            val baseRealtime = if (countDown) {
                nowRealtime + safeSeconds * 1000L
            } else {
                nowRealtime - safeSeconds * 1000L
            }
            views.setViewVisibility(R.id.notif_paused_time, View.GONE)
            views.setViewVisibility(R.id.notif_chronometer, View.VISIBLE)
            views.setChronometerCountDown(R.id.notif_chronometer, countDown)
            views.setChronometer(R.id.notif_chronometer, baseRealtime, null, true)
        }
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
        val manager =
            context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        ensureChannel(context, manager)

        val bitmap = renderSubjectBadgeBitmap(context, iconCodePoint, subjectColor)

        val collapsed = RemoteViews(context.packageName, R.layout.notif_pomodoro_collapsed)
        populateCommonHeader(
            collapsed,
            title = title,
            subtitle = subtitle,
            subjectBitmap = bitmap,
            seconds = seconds,
            pausedTimeText = pausedTimeText,
            countDown = countDown,
            isPaused = isPaused
        )

        val expanded = RemoteViews(context.packageName, R.layout.notif_pomodoro_expanded)
        populateCommonHeader(
            expanded,
            title = title,
            subtitle = subtitle,
            subjectBitmap = bitmap,
            seconds = seconds,
            pausedTimeText = pausedTimeText,
            countDown = countDown,
            isPaused = isPaused
        )

        val primaryBgRes = when (sessionKey) {
            "shortBreak" -> R.drawable.bg_notif_btn_short_break
            "longBreak" -> R.drawable.bg_notif_btn_long_break
            "unbounded" -> R.drawable.bg_notif_btn_unbounded
            else -> R.drawable.bg_notif_btn_focus
        }
        expanded.setInt(R.id.btn_pause_resume, "setBackgroundResource", primaryBgRes)
        expanded.setImageViewResource(
            R.id.btn_pause_resume_icon,
            if (isPaused) R.drawable.ic_notif_play else R.drawable.ic_notif_pause
        )
        expanded.setTextViewText(
            R.id.btn_pause_resume_label,
            if (isPaused) btnResumeText else btnPauseText
        )
        expanded.setTextViewText(R.id.btn_skip_break_label, btnBreakText)
        expanded.setTextViewText(R.id.btn_skip_focus_label, btnFocusText)
        expanded.setTextViewText(R.id.btn_save_unbounded_label, btnSaveText)
        expanded.setTextViewText(R.id.btn_reset_label, btnResetText)
        expanded.setOnClickPendingIntent(
            R.id.btn_pause_resume,
            buildActionPendingIntent(
                context,
                if (isPaused) 105 else 101,
                if (isPaused) {
                    OngoingNotificationBridge.ACTION_RESUME_SESSION
                } else {
                    OngoingNotificationBridge.ACTION_PAUSE_SESSION
                },
                sessionKey
            )
        )

        val skipPendingIntent = buildActionPendingIntent(
            context,
            102,
            OngoingNotificationBridge.ACTION_SKIP_PHASE,
            sessionKey
        )
        when (sessionKey) {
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
                        sessionKey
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
                sessionKey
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

        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(context, CHANNEL_ID)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(context)
        }

        builder
            .setSmallIcon(R.drawable.ic_notification)
            .setColor(accentColor)
            .setStyle(Notification.DecoratedCustomViewStyle())
            .setCustomContentView(collapsed)
            .setCustomBigContentView(expanded)
            .setOngoing(true)
            .setAutoCancel(false)
            .setOnlyAlertOnce(true)
            .setShowWhen(false)
            .setVisibility(Notification.VISIBILITY_PUBLIC)
            .setCategory(Notification.CATEGORY_PROGRESS)
            .setContentIntent(contentPendingIntent)

        manager.notify(NOTIFICATION_ID, builder.build())
    }

    fun cancel(context: Context) {
        val manager =
            context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        manager.cancel(NOTIFICATION_ID)
    }
}
