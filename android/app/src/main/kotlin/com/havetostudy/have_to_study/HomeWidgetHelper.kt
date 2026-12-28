package com.havetostudy.have_to_study

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.res.ColorStateList
import android.content.res.Configuration
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.DashPathEffect
import android.graphics.Paint
import android.graphics.Path
import android.graphics.PorterDuff
import android.graphics.PorterDuffColorFilter
import android.graphics.Rect
import android.graphics.RectF
import android.graphics.Typeface
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.SystemClock
import android.util.Base64
import android.view.View
import android.widget.RemoteViews
import android.widget.RemoteViewsService
import androidx.core.content.ContextCompat
import org.json.JSONArray
import org.json.JSONObject

object HomeWidgetHelper {
    const val CHANNEL_NAME = "com.havetostudy.have_to_study/home_widgets"
    private const val PREFS_NAME = "hts_home_widgets"
    private const val KEY_WEEK_STATS = "week_stats_json"
    private const val KEY_CURRENT_TIMER = "current_timer_json"
    private const val KEY_PENDING_ACTIVITIES = "pending_activities_json"
    private const val KEY_ANCHOR_REALTIME = "timer_anchor_realtime_ms"
    private const val KEY_ANCHOR_SAVED_AT = "timer_anchor_saved_at_ms"
    private const val KEY_ANCHOR_SIGNATURE = "timer_anchor_signature"

    private val DAY_LABEL_IDS = intArrayOf(
        R.id.widget_day_label_0,
        R.id.widget_day_label_1,
        R.id.widget_day_label_2,
        R.id.widget_day_label_3,
        R.id.widget_day_label_4,
        R.id.widget_day_label_5,
        R.id.widget_day_label_6
    )

    fun saveAndUpdateWeekStats(context: Context, json: String) {
        val appContext = context.applicationContext
        appContext.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            .edit()
            .putString(KEY_WEEK_STATS, json)
            .apply()
        updateWeekStatsWidgets(appContext)
    }

    fun saveAndUpdateCurrentTimer(context: Context, json: String) {
        val appContext = context.applicationContext
        val prefs = appContext.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val parsed = try {
            JSONObject(json)
        } catch (_: Throwable) {
            null
        }
        val ringTickOnly = parsed?.optBoolean("ringTickOnly", false) ?: false

        val editor = prefs.edit().putString(KEY_CURRENT_TIMER, json)
        if (!ringTickOnly && parsed != null) {
            val status = parsed.optString("status", "idle")
            if (status == "running") {
                val nowRealtime = SystemClock.elapsedRealtime()
                val countDown = parsed.optBoolean("countDown", true)
                val ms = parsed.optLong("milliseconds", 0L).coerceAtLeast(0L)
                val mode = parsed.optString("mode", "pomodoro")
                val phase = parsed.optString("phaseLabel", "")
                val anchorRealtime = if (countDown) nowRealtime + ms else nowRealtime - ms
                editor
                    .putLong(KEY_ANCHOR_REALTIME, anchorRealtime)
                    .putLong(KEY_ANCHOR_SAVED_AT, nowRealtime)
                    .putString(KEY_ANCHOR_SIGNATURE, "$mode|$phase|$countDown")
            } else {
                editor.putLong(KEY_ANCHOR_REALTIME, 0L)
            }
        }
        editor.apply()

        updateCurrentTimerWidgets(appContext, ringTickOnly = ringTickOnly)
    }

    fun saveAndUpdatePendingActivities(context: Context, json: String) {
        val appContext = context.applicationContext
        appContext.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            .edit()
            .putString(KEY_PENDING_ACTIVITIES, json)
            .apply()
        updatePendingActivitiesWidgets(appContext)
    }

    private fun openAppIntent(context: Context, requestCode: Int): PendingIntent {
        val intent = Intent(context, MainActivity::class.java).apply {
            action = "com.havetostudy.have_to_study.OPEN_FROM_WIDGET_$requestCode"
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or
                Intent.FLAG_ACTIVITY_SINGLE_TOP or
                Intent.FLAG_ACTIVITY_CLEAR_TOP
        }
        return PendingIntent.getActivity(
            context,
            requestCode,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
    }

    private fun openAppIntentTemplate(context: Context, requestCode: Int): PendingIntent {
        val intent = Intent(context, MainActivity::class.java).apply {
            action = "com.havetostudy.have_to_study.OPEN_FROM_WIDGET_LIST_$requestCode"
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or
                Intent.FLAG_ACTIVITY_SINGLE_TOP or
                Intent.FLAG_ACTIVITY_CLEAR_TOP
        }
        val mutableFlag = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            PendingIntent.FLAG_MUTABLE
        } else {
            0
        }
        return PendingIntent.getActivity(
            context,
            requestCode,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or mutableFlag
        )
    }

    internal fun readPendingActivitiesJson(context: Context): JSONObject? {
        val raw = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            .getString(KEY_PENDING_ACTIVITIES, null)
        return try {
            if (!raw.isNullOrBlank()) JSONObject(raw) else null
        } catch (_: Throwable) {
            null
        }
    }

    private fun timerActionIntent(
        context: Context,
        requestCode: Int,
        payload: String
    ): PendingIntent {
        val parts = payload.split("|")
        val actionKey = parts.firstOrNull() ?: "resume"
        val sessionKey = parts.getOrNull(1)
        val broadcastAction = when (actionKey) {
            "pause" -> OngoingNotificationBridge.ACTION_PAUSE_SESSION
            "resume" -> OngoingNotificationBridge.ACTION_RESUME_SESSION
            "skip_phase" -> OngoingNotificationBridge.ACTION_SKIP_PHASE
            "save_unbounded" -> OngoingNotificationBridge.ACTION_SAVE_UNBOUNDED
            "reset" -> OngoingNotificationBridge.ACTION_RESET_SESSION
            else -> OngoingNotificationBridge.ACTION_RESUME_SESSION
        }
        val intent = Intent(context, OngoingSessionActionReceiver::class.java).apply {
            action = broadcastAction
            setPackage(context.packageName)
            if (!sessionKey.isNullOrEmpty()) {
                putExtra(OngoingNotificationBridge.EXTRA_SESSION_KEY, sessionKey)
            }
        }
        return PendingIntent.getBroadcast(
            context,
            requestCode,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
    }

    fun updateWeekStatsWidgets(context: Context, widgetIds: IntArray? = null) {
        val manager = AppWidgetManager.getInstance(context)
        val ids = widgetIds ?: manager.getAppWidgetIds(
            ComponentName(context, WeekStatsWidgetProvider::class.java)
        )
        if (ids.isEmpty()) return

        val raw = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            .getString(KEY_WEEK_STATS, null)
        val json = try {
            if (!raw.isNullOrBlank()) JSONObject(raw) else null
        } catch (_: Throwable) {
            null
        }

        val primaryColor = ContextCompat.getColor(context, R.color.widget_primary)
        val goalBarColor = ContextCompat.getColor(context, R.color.widget_bar_goal)
        val indigoBarColor = ContextCompat.getColor(context, R.color.widget_bar_indigo)
        val trackColor = ContextCompat.getColor(context, R.color.widget_bar_track_soft)
        val borderColor = ContextCompat.getColor(context, R.color.widget_border)
        val secondaryTextColor = ContextCompat.getColor(context, R.color.widget_text_secondary)

        val daySecondsList = IntArray(7) { 0 }
        var dailyGoalSeconds = 0
        var todayIndex = -1
        if (json != null) {
            dailyGoalSeconds = json.optInt("dailyGoalSeconds", 0)
            todayIndex = json.optInt("todayIndex", -1)
            val arr = json.optJSONArray("daySeconds")
            if (arr != null) {
                for (i in 0 until 7) {
                    daySecondsList[i] = arr.optInt(i, 0).coerceAtLeast(0)
                }
            }
        }
        val chartBitmap = renderWeekBarChartBitmap(
            daySeconds = daySecondsList,
            dailyGoalSeconds = dailyGoalSeconds,
            todayIndex = todayIndex,
            goalBarColor = goalBarColor,
            indigoBarColor = indigoBarColor,
            trackColor = trackColor,
            goalLineColor = borderColor
        )

        for (appWidgetId in ids) {
            val views = RemoteViews(context.packageName, R.layout.widget_week_stats)
            views.setOnClickPendingIntent(R.id.widget_week_root, openAppIntent(context, 4101))
            views.setImageViewBitmap(R.id.widget_week_chart, chartBitmap)

            if (json != null) {
                views.setTextViewText(
                    R.id.widget_week_title,
                    json.optString("title", "This week's pace")
                )
                views.setTextViewText(
                    R.id.widget_week_subtitle,
                    json.optString("subtitle", json.optString("totalFormatted", "0h 00m"))
                )
                views.setTextViewText(
                    R.id.widget_week_goal_chip,
                    json.optString("goalChip", "0/5 d")
                )

                val goalCaption = json.optString("goalLineCaption", "")
                if (goalCaption.isNotEmpty()) {
                    views.setViewVisibility(R.id.widget_week_goal_caption, View.VISIBLE)
                    views.setTextViewText(R.id.widget_week_goal_caption, goalCaption)
                } else {
                    views.setViewVisibility(R.id.widget_week_goal_caption, View.GONE)
                }

                val dayLabels = json.optJSONArray("dayLabels") ?: JSONArray()
                for (i in 0 until 7) {
                    val label = dayLabels.optString(i, "")
                    if (label.isNotEmpty()) {
                        views.setTextViewText(DAY_LABEL_IDS[i], label)
                    }
                    views.setTextColor(
                        DAY_LABEL_IDS[i],
                        if (i == todayIndex) primaryColor else secondaryTextColor
                    )
                }
            }

            manager.updateAppWidget(appWidgetId, views)
        }
    }

    private fun renderWeekBarChartBitmap(
        daySeconds: IntArray,
        dailyGoalSeconds: Int,
        todayIndex: Int,
        goalBarColor: Int,
        indigoBarColor: Int,
        trackColor: Int,
        goalLineColor: Int
    ): Bitmap {
        val width = 560
        val height = 180
        val bitmap = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)

        val topPad = 8f
        val bottomPad = 2f
        val chartHeight = height - topPad - bottomPad

        var maxVal = dailyGoalSeconds.toFloat()
        for (sec in daySeconds) {
            if (sec.toFloat() > maxVal) maxVal = sec.toFloat()
        }
        if (maxVal <= 0f) maxVal = 3600f
        val maxY = maxVal * 1.15f

        val slotWidth = width / 7f
        val barWidth = (slotWidth * 0.44f).coerceIn(22f, 36f)
        val topRadius = 11f
        val topRadii = floatArrayOf(
            topRadius, topRadius,
            topRadius, topRadius,
            0f, 0f,
            0f, 0f
        )

        val trackPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = trackColor
            style = Paint.Style.FILL
        }
        val barPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            style = Paint.Style.FILL
        }

        // Draw subtle dashed daily-goal horizontal grid line (matches FlGridData in StatisticsScreen)
        if (dailyGoalSeconds > 0) {
            val goalY = height - bottomPad - (dailyGoalSeconds / maxY) * chartHeight
            val linePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
                color = goalLineColor
                strokeWidth = 3f
                style = Paint.Style.STROKE
                pathEffect = DashPathEffect(floatArrayOf(10f, 10f), 0f)
            }
            canvas.drawLine(0f, goalY, width.toFloat(), goalY, linePaint)
        }

        val path = Path()
        for (i in 0 until 7) {
            val centerX = slotWidth * i + slotWidth / 2f
            val left = centerX - barWidth / 2f
            val right = centerX + barWidth / 2f
            val bottom = height - bottomPad

            // Background vertical track (matches backDrawRodData)
            path.reset()
            path.addRoundRect(RectF(left, topPad, right, bottom), topRadii, Path.Direction.CW)
            canvas.drawPath(path, trackPaint)

            val secs = daySeconds[i]
            if (secs > 0) {
                val barHeight = ((secs / maxY) * chartHeight).coerceAtLeast(topRadius)
                val top = (bottom - barHeight).coerceAtLeast(topPad)
                val isHighlighted = if (dailyGoalSeconds > 0) {
                    secs >= dailyGoalSeconds
                } else {
                    i == todayIndex
                }
                barPaint.color = if (isHighlighted) goalBarColor else indigoBarColor
                path.reset()
                path.addRoundRect(RectF(left, top, right, bottom), topRadii, Path.Direction.CW)
                canvas.drawPath(path, barPaint)
            }
        }

        return bitmap
    }

    fun updateCurrentTimerWidgets(
        context: Context,
        widgetIds: IntArray? = null,
        ringTickOnly: Boolean = false
    ) {
        val manager = AppWidgetManager.getInstance(context)
        val ids = widgetIds ?: manager.getAppWidgetIds(
            ComponentName(context, CurrentTimerWidgetProvider::class.java)
        )
        if (ids.isEmpty()) return

        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val raw = prefs.getString(KEY_CURRENT_TIMER, null)
        val json = try {
            if (!raw.isNullOrBlank()) JSONObject(raw) else null
        } catch (_: Throwable) {
            null
        }

        val isDark = (context.resources.configuration.uiMode and Configuration.UI_MODE_NIGHT_MASK) ==
            Configuration.UI_MODE_NIGHT_YES
        val defaultRingColor = ContextCompat.getColor(context, R.color.widget_primary)
        val darkRingTrackColor = ContextCompat.getColor(context, R.color.widget_surface_variant)

        for (appWidgetId in ids) {
            val options = manager.getAppWidgetOptions(appWidgetId)
            val minHeight = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT, 0)
            val hasRing = minHeight >= 180
            val layoutRes = when {
                minHeight >= 240 -> R.layout.widget_current_timer_large
                minHeight >= 180 -> R.layout.widget_current_timer_medium
                else -> R.layout.widget_current_timer
            }

            if (ringTickOnly && json != null) {
                if (!hasRing) continue
                val status = json.optString("status", "idle")
                val mode = json.optString("mode", "pomodoro")
                val countDown = json.optBoolean("countDown", true)
                val targetOrElapsedMs = json.optLong("milliseconds", 0L)
                val totalMs = json.optLong("totalMilliseconds", 25L * 60L * 1000L)
                val updatedAtEpochMs = json.optLong("updatedAtEpochMs", System.currentTimeMillis())
                val isRunning = status == "running"
                val elapsedSinceUpdate = if (isRunning) {
                    (System.currentTimeMillis() - updatedAtEpochMs).coerceAtLeast(0L)
                } else {
                    0L
                }
                val liveMs = if (countDown) {
                    (targetOrElapsedMs - elapsedSinceUpdate).coerceAtLeast(0L)
                } else {
                    targetOrElapsedMs + elapsedSinceUpdate
                }
                val progress = if (mode == "unbounded") {
                    if (status == "idle") 1f else ((liveMs % 3_600_000L) / 3_600_000f).coerceIn(0.02f, 1f)
                } else {
                    if (totalMs > 0L) (liveMs.toFloat() / totalMs.toFloat()).coerceIn(0f, 1f) else 1f
                }
                val progressPermille = (progress * 1000f).toInt().coerceIn(0, 1000)
                val partialViews = RemoteViews(context.packageName, layoutRes)
                partialViews.setProgressBar(R.id.widget_timer_ring, 1000, progressPermille, false)
                manager.partiallyUpdateAppWidget(appWidgetId, partialViews)
                continue
            }

            val views = RemoteViews(context.packageName, layoutRes)
            views.setOnClickPendingIntent(R.id.widget_timer_root, openAppIntent(context, 4102))

            if (json != null) {
                val status = json.optString("status", "idle")
                val mode = json.optString("mode", "pomodoro")
                val phaseLabel = json.optString("phaseLabel", "FOCUS")
                val subtitle = json.optString("subtitle", "")
                val title = json.optString("title", "Free study")
                val pausedTimeText = json.optString("pausedTimeText", "25:00")
                val countDown = json.optBoolean("countDown", true)
                val targetOrElapsedMs = json.optLong("milliseconds", 0L)
                val totalMs = json.optLong("totalMilliseconds", 25L * 60L * 1000L)
                val updatedAtEpochMs = json.optLong("updatedAtEpochMs", System.currentTimeMillis())
                val primaryPayload = json.optString("primaryAction", "toggle_pause|$mode")
                val secondaryPayload = json.optString("secondaryAction", "")
                val rawRingColor = json.optInt("ringColor", defaultRingColor)
                val ringColor = if (rawRingColor != 0) rawRingColor or (0xFF shl 24) else defaultRingColor

                views.setTextViewText(R.id.widget_timer_phase, phaseLabel)
                views.setTextViewText(R.id.widget_timer_subtitle, subtitle)
                views.setTextViewText(R.id.widget_timer_title, title)

                val isRunning = status == "running"
                val nowRealtime = SystemClock.elapsedRealtime()
                val savedAnchor = prefs.getLong(KEY_ANCHOR_REALTIME, 0L)
                val savedAtRealtime = prefs.getLong(KEY_ANCHOR_SAVED_AT, 0L)
                val savedSig = prefs.getString(KEY_ANCHOR_SIGNATURE, "")
                val hasValidAnchor = isRunning &&
                    savedAnchor > 0L &&
                    nowRealtime >= savedAtRealtime &&
                    savedSig == "$mode|$phaseLabel|$countDown"

                val liveMs = if (hasValidAnchor) {
                    if (countDown) {
                        (savedAnchor - nowRealtime).coerceAtLeast(0L)
                    } else {
                        (nowRealtime - savedAnchor).coerceAtLeast(0L)
                    }
                } else {
                    val elapsedSinceUpdate = if (isRunning) {
                        (System.currentTimeMillis() - updatedAtEpochMs).coerceAtLeast(0L)
                    } else {
                        0L
                    }
                    if (countDown) {
                        (targetOrElapsedMs - elapsedSinceUpdate).coerceAtLeast(0L)
                    } else {
                        targetOrElapsedMs + elapsedSinceUpdate
                    }
                }

                if (hasRing) {
                    val progress = if (mode == "unbounded") {
                        if (status == "idle") {
                            1f
                        } else {
                            ((liveMs % 3_600_000L) / 3_600_000f).coerceIn(0.02f, 1f)
                        }
                    } else {
                        if (totalMs > 0L) {
                            (liveMs.toFloat() / totalMs.toFloat()).coerceIn(0f, 1f)
                        } else {
                            1f
                        }
                    }
                    val progressPermille = (progress * 1000f).toInt().coerceIn(0, 1000)
                    views.setProgressBar(R.id.widget_timer_ring, 1000, progressPermille, false)
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                        val trackColor = if (isDark) {
                            darkRingTrackColor
                        } else {
                            Color.argb(
                                36,
                                Color.red(ringColor),
                                Color.green(ringColor),
                                Color.blue(ringColor)
                            )
                        }
                        views.setColorStateList(
                            R.id.widget_timer_ring,
                            "setProgressTintList",
                            ColorStateList.valueOf(ringColor)
                        )
                        views.setColorStateList(
                            R.id.widget_timer_ring,
                            "setProgressBackgroundTintList",
                            ColorStateList.valueOf(trackColor)
                        )
                    }
                }

                if (isRunning) {
                    val base = if (hasValidAnchor) {
                        savedAnchor
                    } else if (countDown) {
                        nowRealtime + liveMs
                    } else {
                        nowRealtime - liveMs
                    }
                    views.setViewVisibility(R.id.widget_timer_static_time, View.GONE)
                    views.setViewVisibility(R.id.widget_timer_chronometer, View.VISIBLE)
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                        views.setChronometerCountDown(R.id.widget_timer_chronometer, countDown)
                    }
                    views.setChronometer(R.id.widget_timer_chronometer, base, null, true)
                } else {
                    views.setChronometer(
                        R.id.widget_timer_chronometer,
                        nowRealtime,
                        null,
                        false
                    )
                    views.setViewVisibility(R.id.widget_timer_chronometer, View.GONE)
                    views.setViewVisibility(R.id.widget_timer_static_time, View.VISIBLE)
                    views.setTextViewText(R.id.widget_timer_static_time, pausedTimeText)
                }

                views.setImageViewResource(
                    R.id.widget_timer_primary_btn,
                    if (isRunning) R.drawable.ic_notif_pause else R.drawable.ic_notif_play
                )
                views.setOnClickPendingIntent(
                    R.id.widget_timer_primary_btn,
                    timerActionIntent(context, 4201, primaryPayload)
                )

                if (secondaryPayload.isNotEmpty() && status != "idle") {
                    val secIcon = if (mode == "unbounded") {
                        R.drawable.ic_notif_save
                    } else {
                        R.drawable.ic_notif_skip_teal
                    }
                    views.setImageViewResource(R.id.widget_timer_secondary_btn, secIcon)
                    views.setViewVisibility(R.id.widget_timer_secondary_btn, View.VISIBLE)
                    views.setOnClickPendingIntent(
                        R.id.widget_timer_secondary_btn,
                        timerActionIntent(context, 4202, secondaryPayload)
                    )
                } else {
                    views.setViewVisibility(R.id.widget_timer_secondary_btn, View.GONE)
                }
            } else {
                if (hasRing) {
                    views.setProgressBar(R.id.widget_timer_ring, 1000, 1000, false)
                }
                views.setOnClickPendingIntent(
                    R.id.widget_timer_primary_btn,
                    timerActionIntent(context, 4201, "resume|pomodoro")
                )
            }

            manager.updateAppWidget(appWidgetId, views)
        }
    }

    fun updatePendingActivitiesWidgets(context: Context, widgetIds: IntArray? = null) {
        val manager = AppWidgetManager.getInstance(context)
        val ids = widgetIds ?: manager.getAppWidgetIds(
            ComponentName(context, PendingActivitiesWidgetProvider::class.java)
        )
        if (ids.isEmpty()) return

        val json = readPendingActivitiesJson(context)

        for (appWidgetId in ids) {
            val views = RemoteViews(context.packageName, R.layout.widget_pending_activities)
            views.setOnClickPendingIntent(R.id.widget_pending_root, openAppIntent(context, 4103))

            val serviceIntent = Intent(context, PendingActivitiesWidgetService::class.java).apply {
                putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, appWidgetId)
                data = Uri.parse(toUri(Intent.URI_INTENT_SCHEME))
            }
            @Suppress("DEPRECATION")
            views.setRemoteAdapter(R.id.widget_pending_list, serviceIntent)
            views.setEmptyView(R.id.widget_pending_list, R.id.widget_pending_empty)
            views.setPendingIntentTemplate(
                R.id.widget_pending_list,
                openAppIntentTemplate(context, 4120)
            )

            if (json != null) {
                views.setTextViewText(
                    R.id.widget_pending_title,
                    json.optString("title", "PENDING ACTIVITIES")
                )
                views.setTextViewText(
                    R.id.widget_pending_count,
                    json.optString("countLabel", "0")
                )
                views.setTextViewText(
                    R.id.widget_pending_empty_title,
                    json.optString("emptyTitle", "All caught up")
                )
                views.setTextViewText(
                    R.id.widget_pending_empty_sub,
                    json.optString("emptySubtitle", "No pending activities")
                )
            }

            manager.updateAppWidget(appWidgetId, views)
        }
        manager.notifyAppWidgetViewDataChanged(ids, R.id.widget_pending_list)
    }

    internal fun renderDotBitmap(color: Int): Bitmap {
        val size = 21
        val bitmap = Bitmap.createBitmap(size, size, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        val paint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            this.color = color
            style = Paint.Style.FILL
        }
        canvas.drawCircle(size / 2f, size / 2f, size / 2f, paint)
        return bitmap
    }

    internal fun renderSubjectIconBadgeBitmap(
        subjectColor: Int,
        isDark: Boolean,
        iconPngBase64: String,
        fallbackLabel: String
    ): Bitmap {
        val size = 102
        val bitmap = Bitmap.createBitmap(size, size, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)

        val bgAlpha = if (isDark) 56 else 36
        val bgColor = Color.argb(
            bgAlpha,
            Color.red(subjectColor),
            Color.green(subjectColor),
            Color.blue(subjectColor)
        )
        val bgPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = bgColor
            style = Paint.Style.FILL
        }
        canvas.drawRoundRect(RectF(0f, 0f, size.toFloat(), size.toFloat()), 30f, 30f, bgPaint)

        var drewIcon = false
        if (iconPngBase64.isNotEmpty()) {
            try {
                val bytes = Base64.decode(iconPngBase64, Base64.DEFAULT)
                val glyph = BitmapFactory.decodeByteArray(bytes, 0, bytes.size)
                if (glyph != null) {
                    val iconPaint = Paint(Paint.ANTI_ALIAS_FLAG or Paint.FILTER_BITMAP_FLAG).apply {
                        colorFilter = PorterDuffColorFilter(subjectColor, PorterDuff.Mode.SRC_IN)
                    }
                    val pad = 22
                    val dst = Rect(pad, pad, size - pad, size - pad)
                    canvas.drawBitmap(glyph, null, dst, iconPaint)
                    glyph.recycle()
                    drewIcon = true
                }
            } catch (_: Throwable) {
                // Fallback to initial below
            }
        }

        if (!drewIcon) {
            val initial = fallbackLabel.trim().firstOrNull()?.uppercaseChar()?.toString() ?: "•"
            val textPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
                color = subjectColor
                textSize = 44f
                typeface = Typeface.DEFAULT_BOLD
                textAlign = Paint.Align.CENTER
            }
            val fm = textPaint.fontMetrics
            val baseline = size / 2f - (fm.ascent + fm.descent) / 2f
            canvas.drawText(initial, size / 2f, baseline, textPaint)
        }

        return bitmap
    }

    internal fun renderGoalProgressBitmap(
        progress: Float,
        trackColor: Int,
        fillColor: Int
    ): Bitmap {
        val width = 320
        val height = 10
        val radius = height / 2f
        val bitmap = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)

        val trackPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = trackColor
            style = Paint.Style.FILL
        }
        canvas.drawRoundRect(RectF(0f, 0f, width.toFloat(), height.toFloat()), radius, radius, trackPaint)

        if (progress > 0f) {
            val fillWidth = (width * progress).coerceAtLeast(height.toFloat()).coerceAtMost(width.toFloat())
            val fillPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
                color = fillColor
                style = Paint.Style.FILL
            }
            canvas.drawRoundRect(RectF(0f, 0f, fillWidth, height.toFloat()), radius, radius, fillPaint)
        }

        return bitmap
    }
}

class WeekStatsWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        HomeWidgetHelper.updateWeekStatsWidgets(context, appWidgetIds)
    }
}

class CurrentTimerWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        HomeWidgetHelper.updateCurrentTimerWidgets(context, appWidgetIds)
    }

    override fun onAppWidgetOptionsChanged(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
        newOptions: Bundle
    ) {
        super.onAppWidgetOptionsChanged(context, appWidgetManager, appWidgetId, newOptions)
        HomeWidgetHelper.updateCurrentTimerWidgets(context, intArrayOf(appWidgetId))
    }
}

class PendingActivitiesWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        HomeWidgetHelper.updatePendingActivitiesWidgets(context, appWidgetIds)
    }
}

class PendingActivitiesWidgetService : RemoteViewsService() {
    override fun onGetViewFactory(intent: Intent): RemoteViewsFactory {
        return PendingActivitiesRemoteViewsFactory(applicationContext)
    }
}

private class PendingActivitiesRemoteViewsFactory(
    private val context: Context
) : RemoteViewsService.RemoteViewsFactory {
    private var items: JSONArray = JSONArray()
    private var iconMap: JSONObject = JSONObject()

    override fun onCreate() {
        loadData()
    }

    override fun onDataSetChanged() {
        loadData()
    }

    private fun loadData() {
        val json = HomeWidgetHelper.readPendingActivitiesJson(context)
        items = json?.optJSONArray("items") ?: JSONArray()
        iconMap = json?.optJSONObject("iconMap") ?: JSONObject()
    }

    override fun onDestroy() {
        items = JSONArray()
        iconMap = JSONObject()
    }

    override fun getCount(): Int = items.length()

    override fun getViewAt(position: Int): RemoteViews {
        val views = RemoteViews(context.packageName, R.layout.widget_pending_activity_item)
        if (position < 0 || position >= items.length()) return views
        val item = items.optJSONObject(position) ?: return views

        val isDark = (context.resources.configuration.uiMode and Configuration.UI_MODE_NIGHT_MASK) ==
            Configuration.UI_MODE_NIGHT_YES
        val secondaryTextColor = ContextCompat.getColor(context, R.color.widget_text_secondary)
        val borderColor = ContextCompat.getColor(context, R.color.widget_border)
        val dangerColor = ContextCompat.getColor(context, R.color.widget_danger)
        val warningColor = ContextCompat.getColor(context, R.color.widget_warning)
        val successColor = ContextCompat.getColor(context, R.color.widget_success)
        val examFg = ContextCompat.getColor(context, R.color.widget_exam_fg)
        val assignmentFg = ContextCompat.getColor(context, R.color.widget_assignment_fg)
        val activityFg = ContextCompat.getColor(context, R.color.widget_activity_fg)

        val defaultSubjectColor = Color.parseColor(if (isDark) "#F07167" else "#B74134")
        val rawSubColor = if (isDark) {
            item.optInt("subjectColorDark", item.optInt("subjectColor", defaultSubjectColor))
        } else {
            item.optInt("subjectColorLight", item.optInt("subjectColor", defaultSubjectColor))
        }
        val subjectColor = rawSubColor or (0xFF shl 24)
        val iconKey = item.optString("iconKey", "")
        val iconBase64 = if (iconKey.isNotEmpty()) {
            iconMap.optString(iconKey, item.optString("iconPngBase64", ""))
        } else {
            item.optString("iconPngBase64", "")
        }
        val subjectName = item.optString("subjectName", "")
        val typeKey = item.optString("typeKey", "academicActivity")
        val typeLabel = item.optString("typeLabel", "")
        val typeColor = when (typeKey) {
            "exam" -> examFg
            "assignment" -> assignmentFg
            else -> activityFg
        }

        views.setImageViewBitmap(
            R.id.widget_pending_item_icon,
            HomeWidgetHelper.renderSubjectIconBadgeBitmap(
                subjectColor = typeColor,
                isDark = isDark,
                iconPngBase64 = iconBase64,
                fallbackLabel = typeLabel
            )
        )

        views.setTextViewText(R.id.widget_pending_item_title, item.optString("title", ""))

        val dueState = item.optString("dueState", "normal")
        val dueColor = when (dueState) {
            "overdue" -> dangerColor
            "soon" -> warningColor
            else -> secondaryTextColor
        }
        views.setInt(R.id.widget_pending_item_clock, "setColorFilter", dueColor)
        views.setTextViewText(R.id.widget_pending_item_due, item.optString("dueLabel", ""))
        views.setTextColor(R.id.widget_pending_item_due, dueColor)

        if (subjectName.isNotEmpty()) {
            views.setViewVisibility(R.id.widget_pending_item_sep, View.VISIBLE)
            views.setViewVisibility(R.id.widget_pending_item_subject_dot, View.VISIBLE)
            views.setViewVisibility(R.id.widget_pending_item_subject, View.VISIBLE)
            views.setImageViewBitmap(
                R.id.widget_pending_item_subject_dot,
                HomeWidgetHelper.renderDotBitmap(subjectColor)
            )
            views.setTextViewText(R.id.widget_pending_item_subject, subjectName)
        } else {
            views.setViewVisibility(R.id.widget_pending_item_sep, View.GONE)
            views.setViewVisibility(R.id.widget_pending_item_subject_dot, View.GONE)
            views.setViewVisibility(R.id.widget_pending_item_subject, View.GONE)
        }

        val hasGoal = item.optBoolean("hasGoal", false)
        if (hasGoal) {
            val goalProgress = item.optDouble("goalProgress", 0.0).toFloat().coerceIn(0f, 1f)
            val fillColor = if (goalProgress >= 1f) successColor else subjectColor
            views.setViewVisibility(R.id.widget_pending_item_progress, View.VISIBLE)
            views.setImageViewBitmap(
                R.id.widget_pending_item_progress,
                HomeWidgetHelper.renderGoalProgressBitmap(
                    progress = goalProgress,
                    trackColor = borderColor,
                    fillColor = fillColor
                )
            )
        } else {
            views.setViewVisibility(R.id.widget_pending_item_progress, View.GONE)
        }

        views.setOnClickFillInIntent(R.id.widget_pending_item_root, Intent())
        return views
    }

    override fun getLoadingView(): RemoteViews? = null

    override fun getViewTypeCount(): Int = 1

    override fun getItemId(position: Int): Long {
        val id = items.optJSONObject(position)?.optString("id", "")
        return if (!id.isNullOrEmpty()) id.hashCode().toLong() else position.toLong()
    }

    override fun hasStableIds(): Boolean = true
}
