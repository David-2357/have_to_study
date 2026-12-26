package com.havetostudy.have_to_study

import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.content.res.ColorStateList
import android.graphics.Color
import android.os.Build
import android.os.IBinder
import android.widget.RemoteViews
import org.json.JSONObject
import java.util.LinkedHashMap
import java.util.Locale

data class ActiveReminderPayload(
    val id: Int,
    val title: String,
    val body: String,
    val colorValue: Int
)

data class StoredReminderEntry(
    val title: String,
    val body: String,
    val triggerAtEpochMs: Long,
    val colorValue: Int
)

object ReminderNotificationHelper {
    const val CHANNEL_NAME = "com.havetostudy.have_to_study/reminder_notification"

    private const val NOTIF_CHANNEL_ID = "calendar_reminders_channel"
    private const val NOTIF_CHANNEL_TITLE = "Recordatorios"
    private const val NOTIF_CHANNEL_DESC = "Recordatorios programados en el calendario"
    private const val PREFS_NAME = "hts_scheduled_reminders"

    private const val ACTION_PREFIX = "com.havetostudy.have_to_study.TRIGGER_REMINDER"
    const val ACTION_DISMISS_PREFIX = "com.havetostudy.have_to_study.DISMISS_REMINDER"

    const val EXTRA_ID = "extra_reminder_notif_id"
    const val EXTRA_TITLE = "extra_reminder_title"
    const val EXTRA_BODY = "extra_reminder_body"
    const val EXTRA_COLOR = "extra_reminder_color"
    const val EXTRA_DISMISS_ON_OPEN_ID = "extra_dismiss_reminder_on_open_id"

    const val DEFAULT_PRIMARY_COLOR = 0xFFB74134.toInt()
    private const val MISSED_GRACE_WINDOW_MS = 12L * 60L * 60L * 1000L

    fun normalizeOpaqueColor(rawColor: Int?): Int {
        if (rawColor == null || rawColor == 0) return DEFAULT_PRIMARY_COLOR
        return rawColor or (0xFF shl 24)
    }

    private fun linearizeChannel(channel: Int): Double {
        val c = channel / 255.0
        return if (c <= 0.04045) c / 12.92 else Math.pow((c + 0.055) / 1.055, 2.4)
    }

    private fun calculateRelativeLuminance(color: Int): Double {
        val r = linearizeChannel(Color.red(color))
        val g = linearizeChannel(Color.green(color))
        val b = linearizeChannel(Color.blue(color))
        return 0.2126 * r + 0.7152 * g + 0.0722 * b
    }

    /**
     * Darkens bright subject colors just enough for the reminder notification so
     * Android SystemUI and our custom fallback layout always render crisp white text
     * while leaving already-dark colors untouched.
     */
    private fun darkenForWhiteText(color: Int): Int {
        val opaque = color or (0xFF shl 24)
        // Contrast >= 4.5:1 against white requires relative luminance <= 0.183.
        if (calculateRelativeLuminance(opaque) <= 0.183) {
            return opaque
        }
        val hsv = FloatArray(3)
        Color.colorToHSV(opaque, hsv)
        var candidate = opaque
        for (step in 1..20) {
            hsv[2] = (hsv[2] * 0.90f).coerceAtLeast(0.05f)
            candidate = Color.HSVToColor(0xFF, hsv)
            if (calculateRelativeLuminance(candidate) <= 0.183) {
                return candidate
            }
        }
        return candidate
    }

    fun ensureChannel(manager: NotificationManager) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                NOTIF_CHANNEL_ID,
                NOTIF_CHANNEL_TITLE,
                NotificationManager.IMPORTANCE_HIGH
            ).apply {
                description = NOTIF_CHANNEL_DESC
                enableVibration(true)
                setShowBadge(true)
            }
            manager.createNotificationChannel(channel)
        }
    }

    /**
     * Builds the full-card solid colorized system notification used by
     * [ReminderForegroundService] (`setColorized(true)` paints the entire OS notification card
     * in the subject's color, or primary `#B74134` when the reminder has no subject)
     * with a unique per-notification group key so Android never bundles it with other alerts.
     */
    fun buildFullColorizedNotification(
        context: Context,
        id: Int,
        title: String,
        body: String,
        colorValue: Int,
        onlyAlertOnce: Boolean
    ): Notification {
        val appContext = context.applicationContext
        val manager =
            appContext.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        ensureChannel(manager)

        val resolvedColor = darkenForWhiteText(normalizeOpaqueColor(colorValue))
        val contentPendingIntent = buildOpenAppPendingIntent(appContext, id)
        val dismissPendingIntent = buildDismissPendingIntent(appContext, id)

        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(appContext, NOTIF_CHANNEL_ID)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(appContext)
        }

        builder
            .setSmallIcon(R.drawable.ic_notification)
            .setColor(resolvedColor)
            .setContentTitle(title)
            .setContentText(body)
            .setStyle(
                Notification.BigTextStyle()
                    .setBigContentTitle(title)
                    .bigText(body)
            )
            // Unique group key prevents Android SystemUI from auto-grouping this
            // reminder with Pomodoro, Unattended Subject, or Priority notifications.
            .setGroup("hts_reminder_standalone_$id")
            .setOngoing(false)
            .setAutoCancel(true)
            .setOnlyAlertOnce(onlyAlertOnce)
            .setShowWhen(true)
            .setWhen(System.currentTimeMillis())
            .setVisibility(Notification.VISIBILITY_PUBLIC)
            .setCategory(Notification.CATEGORY_REMINDER)
            .setContentIntent(contentPendingIntent)
            .setDeleteIntent(dismissPendingIntent)

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            builder.setColorized(true)
            builder.setGroupAlertBehavior(Notification.GROUP_ALERT_ALL)
        } else {
            @Suppress("DEPRECATION")
            builder.setPriority(Notification.PRIORITY_HIGH)
            @Suppress("DEPRECATION")
            builder.setDefaults(Notification.DEFAULT_ALL)
        }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            builder.setForegroundServiceBehavior(Notification.FOREGROUND_SERVICE_IMMEDIATE)
        }

        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            val dismissLabel = if (Locale.getDefault().language.startsWith("es")) {
                "Descartar"
            } else {
                "Dismiss"
            }
            val action = Notification.Action.Builder(
                R.drawable.ic_notif_close,
                dismissLabel,
                dismissPendingIntent
            ).build()
            builder.addAction(action)
        }

        return builder.build()
    }

    private fun applyFallbackRemoteViewsColors(
        views: RemoteViews,
        title: String,
        body: String,
        resolvedColor: Int
    ) {
        views.setTextViewText(R.id.notif_reminder_title, title)
        views.setTextViewText(R.id.notif_reminder_body, body)

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            views.setColorStateList(
                R.id.notif_reminder_root,
                "setBackgroundTintList",
                ColorStateList.valueOf(resolvedColor)
            )
        } else {
            views.setInt(R.id.notif_reminder_root, "setBackgroundColor", resolvedColor)
        }

        views.setTextColor(R.id.notif_reminder_title, Color.WHITE)
        views.setTextColor(R.id.notif_reminder_body, 0xEBFFFFFF.toInt())
    }

    /**
     * Fallback custom-layout notification if Android restricts starting a foreground
     * service from the background (e.g. inexact alarm when exact alarm permission is denied).
     */
    fun showFallbackCustomNotification(
        context: Context,
        id: Int,
        title: String,
        body: String,
        colorValue: Int
    ) {
        val appContext = context.applicationContext
        val manager =
            appContext.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        ensureChannel(manager)

        val resolvedColor = darkenForWhiteText(normalizeOpaqueColor(colorValue))

        val collapsed = RemoteViews(appContext.packageName, R.layout.notif_reminder_collapsed).also {
            applyFallbackRemoteViewsColors(it, title, body, resolvedColor)
        }
        val expanded = RemoteViews(appContext.packageName, R.layout.notif_reminder_expanded).also {
            applyFallbackRemoteViewsColors(it, title, body, resolvedColor)
        }

        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(appContext, NOTIF_CHANNEL_ID)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(appContext)
        }

        builder
            .setSmallIcon(R.drawable.ic_notification)
            .setColor(resolvedColor)
            .setContentTitle(title)
            .setContentText(body)
            .setStyle(Notification.DecoratedCustomViewStyle())
            .setCustomContentView(collapsed)
            .setCustomBigContentView(expanded)
            .setCustomHeadsUpContentView(expanded)
            .setGroup("hts_reminder_standalone_$id")
            .setAutoCancel(true)
            .setShowWhen(true)
            .setWhen(System.currentTimeMillis())
            .setVisibility(Notification.VISIBILITY_PUBLIC)
            .setCategory(Notification.CATEGORY_REMINDER)
            .setContentIntent(buildOpenAppPendingIntent(appContext, id))

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            builder.setColorized(true)
            builder.setGroupAlertBehavior(Notification.GROUP_ALERT_ALL)
        } else {
            @Suppress("DEPRECATION")
            builder.setPriority(Notification.PRIORITY_HIGH)
            @Suppress("DEPRECATION")
            builder.setDefaults(Notification.DEFAULT_ALL)
        }

        manager.notify(id, builder.build())
    }

    fun showNotification(
        context: Context,
        id: Int,
        title: String,
        body: String,
        colorValue: Int = DEFAULT_PRIMARY_COLOR
    ) {
        val appContext = context.applicationContext
        val resolvedColor = normalizeOpaqueColor(colorValue)
        val startedFgs = ReminderForegroundService.showColorized(
            context = appContext,
            id = id,
            title = title,
            body = body,
            colorValue = resolvedColor
        )
        if (!startedFgs) {
            showFallbackCustomNotification(appContext, id, title, body, resolvedColor)
        }
    }

    fun dismissDisplayedReminder(context: Context, id: Int) {
        val appContext = context.applicationContext
        ReminderForegroundService.dismissReminder(appContext, id)
        val manager =
            appContext.getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager
        manager?.cancel(id)
    }

    private fun buildOpenAppPendingIntent(appContext: Context, id: Int): PendingIntent {
        val openIntent = Intent(appContext, MainActivity::class.java).apply {
            action = "com.havetostudy.have_to_study.OPEN_REMINDER.$id"
            flags = Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP
            putExtra(EXTRA_DISMISS_ON_OPEN_ID, id)
        }
        return PendingIntent.getActivity(
            appContext,
            id,
            openIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
    }

    private fun buildDismissPendingIntent(appContext: Context, id: Int): PendingIntent {
        val dismissIntent = Intent(appContext, ReminderDismissReceiver::class.java).apply {
            action = "$ACTION_DISMISS_PREFIX.$id"
            setPackage(appContext.packageName)
            putExtra(EXTRA_ID, id)
        }
        return PendingIntent.getBroadcast(
            appContext,
            id,
            dismissIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
    }

    fun scheduleReminder(
        context: Context,
        id: Int,
        title: String,
        body: String,
        triggerAtEpochMs: Long,
        colorValue: Int = DEFAULT_PRIMARY_COLOR
    ) {
        val appContext = context.applicationContext
        val resolvedColor = normalizeOpaqueColor(colorValue)
        saveScheduledEntry(appContext, id, title, body, triggerAtEpochMs, resolvedColor)
        registerAlarm(appContext, id, title, body, triggerAtEpochMs, resolvedColor)
    }

    private fun registerAlarm(
        appContext: Context,
        id: Int,
        title: String,
        body: String,
        triggerAtEpochMs: Long,
        colorValue: Int
    ) {
        val alarmManager =
            appContext.getSystemService(Context.ALARM_SERVICE) as? AlarmManager ?: return
        val pendingIntent = buildAlarmPendingIntent(
            context = appContext,
            id = id,
            title = title,
            body = body,
            colorValue = colorValue,
            flags = PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        ) ?: return

        val canExact = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            alarmManager.canScheduleExactAlarms()
        } else {
            true
        }

        if (canExact) {
            try {
                alarmManager.setExactAndAllowWhileIdle(
                    AlarmManager.RTC_WAKEUP,
                    triggerAtEpochMs,
                    pendingIntent
                )
                return
            } catch (_: SecurityException) {
                // Fall through to inexact alarm if exact alarm permission was revoked.
            }
        }

        alarmManager.setAndAllowWhileIdle(
            AlarmManager.RTC_WAKEUP,
            triggerAtEpochMs,
            pendingIntent
        )
    }

    fun cancelReminders(context: Context, ids: List<Int>) {
        val appContext = context.applicationContext
        val alarmManager = appContext.getSystemService(Context.ALARM_SERVICE) as? AlarmManager
        val prefs = appContext.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val editor = prefs.edit()

        for (id in ids) {
            editor.remove(id.toString())
            val existingPending = buildAlarmPendingIntent(
                context = appContext,
                id = id,
                title = null,
                body = null,
                colorValue = null,
                flags = PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            if (existingPending != null) {
                alarmManager?.cancel(existingPending)
                existingPending.cancel()
            }
            dismissDisplayedReminder(appContext, id)
        }
        editor.commit()
    }

    fun cancelAllReminders(context: Context) {
        val appContext = context.applicationContext
        val prefs = appContext.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val storedIds = prefs.all.keys.mapNotNull { it.toIntOrNull() }
        if (storedIds.isNotEmpty()) {
            cancelReminders(appContext, storedIds)
        }
        ReminderForegroundService.dismissAll(appContext)
        prefs.edit().clear().commit()
    }

    fun consumeDueStoredEntry(
        context: Context,
        id: Int
    ): StoredReminderEntry? {
        val appContext = context.applicationContext
        val prefs = appContext.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val raw = prefs.getString(id.toString(), null)
        if (raw.isNullOrBlank()) return null

        val parsed = try {
            val json = JSONObject(raw)
            StoredReminderEntry(
                title = json.optString("title", ""),
                body = json.optString("body", ""),
                triggerAtEpochMs = json.optLong("triggerAtEpochMs", 0L),
                colorValue = normalizeOpaqueColor(
                    if (json.has("colorValue")) json.optInt("colorValue") else DEFAULT_PRIMARY_COLOR
                )
            )
        } catch (_: Throwable) {
            prefs.edit().remove(id.toString()).commit()
            return null
        }

        if (parsed.title.isBlank()) {
            prefs.edit().remove(id.toString()).commit()
            return null
        }

        val now = System.currentTimeMillis()
        // If this reminder was rescheduled to a later date (> 60s in the future)
        // and an older OS alarm fired early, re-arm for the updated timestamp
        // instead of firing prematurely or consuming the updated entry.
        if (parsed.triggerAtEpochMs > now + 60_000L) {
            registerAlarm(
                appContext = appContext,
                id = id,
                title = parsed.title,
                body = parsed.body,
                triggerAtEpochMs = parsed.triggerAtEpochMs,
                colorValue = parsed.colorValue
            )
            return null
        }

        prefs.edit().remove(id.toString()).commit()
        return parsed
    }

    fun rescheduleStoredRemindersOnBoot(context: Context) {
        val appContext = context.applicationContext
        val prefs = appContext.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val allEntries = HashMap(prefs.all)
        if (allEntries.isEmpty()) return

        val now = System.currentTimeMillis()
        val staleEditor = prefs.edit()
        var hasRemovals = false

        for ((key, value) in allEntries) {
            val id = key.toIntOrNull()
            val raw = value as? String
            if (id == null || raw.isNullOrBlank()) {
                staleEditor.remove(key)
                hasRemovals = true
                continue
            }
            try {
                val json = JSONObject(raw)
                val title = json.optString("title", "")
                val body = json.optString("body", "")
                val triggerAt = json.optLong("triggerAtEpochMs", 0L)
                val colorValue = normalizeOpaqueColor(
                    if (json.has("colorValue")) json.optInt("colorValue") else DEFAULT_PRIMARY_COLOR
                )
                if (title.isBlank() || triggerAt <= 0L) {
                    staleEditor.remove(key)
                    hasRemovals = true
                    continue
                }

                if (triggerAt > now) {
                    registerAlarm(appContext, id, title, body, triggerAt, colorValue)
                } else if (now - triggerAt <= MISSED_GRACE_WINDOW_MS) {
                    showNotification(appContext, id, title, body, colorValue)
                    staleEditor.remove(key)
                    hasRemovals = true
                } else {
                    staleEditor.remove(key)
                    hasRemovals = true
                }
            } catch (_: Throwable) {
                staleEditor.remove(key)
                hasRemovals = true
            }
        }

        if (hasRemovals) {
            staleEditor.apply()
        }
    }

    private fun saveScheduledEntry(
        appContext: Context,
        id: Int,
        title: String,
        body: String,
        triggerAtEpochMs: Long,
        colorValue: Int
    ) {
        val json = JSONObject().apply {
            put("id", id)
            put("title", title)
            put("body", body)
            put("triggerAtEpochMs", triggerAtEpochMs)
            put("colorValue", colorValue)
        }
        appContext
            .getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            .edit()
            .putString(id.toString(), json.toString())
            .commit()
    }

    private fun buildAlarmPendingIntent(
        context: Context,
        id: Int,
        title: String?,
        body: String?,
        colorValue: Int?,
        flags: Int
    ): PendingIntent? {
        val intent = Intent(context, ReminderAlarmReceiver::class.java).apply {
            action = "$ACTION_PREFIX.$id"
            setPackage(context.packageName)
            putExtra(EXTRA_ID, id)
            if (title != null) putExtra(EXTRA_TITLE, title)
            if (body != null) putExtra(EXTRA_BODY, body)
            if (colorValue != null) putExtra(EXTRA_COLOR, colorValue)
        }
        return PendingIntent.getBroadcast(context, id, intent, flags)
    }
}

class ReminderForegroundService : Service() {
    companion object {
        private const val ACTION_SHOW = "com.havetostudy.have_to_study.REMINDER_FGS_SHOW"
        private const val ACTION_DISMISS = "com.havetostudy.have_to_study.REMINDER_FGS_DISMISS"
        private const val ACTION_DISMISS_ALL = "com.havetostudy.have_to_study.REMINDER_FGS_DISMISS_ALL"

        private val activePayloads = LinkedHashMap<Int, ActiveReminderPayload>()

        @Synchronized
        private fun hasActivePayloads(): Boolean = activePayloads.isNotEmpty()

        fun showColorized(
            context: Context,
            id: Int,
            title: String,
            body: String,
            colorValue: Int
        ): Boolean {
            val intent = Intent(context, ReminderForegroundService::class.java).apply {
                action = ACTION_SHOW
                putExtra(ReminderNotificationHelper.EXTRA_ID, id)
                putExtra(ReminderNotificationHelper.EXTRA_TITLE, title)
                putExtra(ReminderNotificationHelper.EXTRA_BODY, body)
                putExtra(ReminderNotificationHelper.EXTRA_COLOR, colorValue)
            }
            return try {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                    context.startForegroundService(intent)
                } else {
                    context.startService(intent)
                }
                true
            } catch (_: Throwable) {
                false
            }
        }

        fun dismissReminder(context: Context, id: Int) {
            if (!hasActivePayloads()) return
            val intent = Intent(context, ReminderForegroundService::class.java).apply {
                action = ACTION_DISMISS
                putExtra(ReminderNotificationHelper.EXTRA_ID, id)
            }
            try {
                context.startService(intent)
            } catch (_: Throwable) {}
        }

        fun dismissAll(context: Context) {
            if (!hasActivePayloads()) return
            try {
                synchronized(this) {
                    activePayloads.clear()
                }
                context.stopService(Intent(context, ReminderForegroundService::class.java))
            } catch (_: Throwable) {}
        }
    }

    private var currentForegroundId: Int = -1

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        when (intent?.action) {
            ACTION_SHOW -> {
                val id = intent.getIntExtra(ReminderNotificationHelper.EXTRA_ID, -1)
                val title = intent.getStringExtra(ReminderNotificationHelper.EXTRA_TITLE) ?: ""
                val body = intent.getStringExtra(ReminderNotificationHelper.EXTRA_BODY) ?: ""
                val colorValue = ReminderNotificationHelper.normalizeOpaqueColor(
                    intent.getIntExtra(
                        ReminderNotificationHelper.EXTRA_COLOR,
                        ReminderNotificationHelper.DEFAULT_PRIMARY_COLOR
                    )
                )
                if (id < 0 || title.isBlank()) {
                    if (activePayloads.isEmpty()) stopForegroundAndSelf()
                    return START_NOT_STICKY
                }

                val previousId = currentForegroundId
                val previousPayload = synchronized(Companion) {
                    val prev = if (previousId >= 0 && previousId != id) {
                        activePayloads[previousId]
                    } else {
                        null
                    }
                    activePayloads[id] = ActiveReminderPayload(id, title, body, colorValue)
                    prev
                }

                val notification = ReminderNotificationHelper.buildFullColorizedNotification(
                    context = applicationContext,
                    id = id,
                    title = title,
                    body = body,
                    colorValue = colorValue,
                    onlyAlertOnce = false
                )
                promoteToForeground(id, notification)

                if (previousPayload != null) {
                    ReminderNotificationHelper.showFallbackCustomNotification(
                        context = applicationContext,
                        id = previousPayload.id,
                        title = previousPayload.title,
                        body = previousPayload.body,
                        colorValue = previousPayload.colorValue
                    )
                }
                return START_NOT_STICKY
            }
            ACTION_DISMISS -> {
                val id = intent.getIntExtra(ReminderNotificationHelper.EXTRA_ID, -1)
                val nextToPromote: ActiveReminderPayload? = synchronized(Companion) {
                    activePayloads.remove(id)
                    activePayloads.values.lastOrNull()
                }
                val manager =
                    getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager
                manager?.cancel(id)

                if (nextToPromote == null) {
                    stopForegroundAndSelf()
                } else if (id == currentForegroundId) {
                    val promoted = ReminderNotificationHelper.buildFullColorizedNotification(
                        context = applicationContext,
                        id = nextToPromote.id,
                        title = nextToPromote.title,
                        body = nextToPromote.body,
                        colorValue = nextToPromote.colorValue,
                        onlyAlertOnce = true
                    )
                    promoteToForeground(nextToPromote.id, promoted)
                }
                return START_NOT_STICKY
            }
            ACTION_DISMISS_ALL -> {
                synchronized(Companion) {
                    activePayloads.clear()
                }
                stopForegroundAndSelf()
                return START_NOT_STICKY
            }
            else -> {
                if (synchronized(Companion) { activePayloads.isEmpty() }) {
                    stopForegroundAndSelf()
                }
                return START_NOT_STICKY
            }
        }
    }

    private fun promoteToForeground(id: Int, notification: Notification) {
        currentForegroundId = id
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
                startForeground(
                    id,
                    notification,
                    ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE
                )
            } else {
                startForeground(id, notification)
            }
        } catch (_: Throwable) {
            try {
                startForeground(id, notification)
            } catch (_: Throwable) {
                stopSelf()
            }
        }
    }

    private fun stopForegroundAndSelf() {
        currentForegroundId = -1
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
}

class ReminderDismissReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent?) {
        val id = intent?.getIntExtra(ReminderNotificationHelper.EXTRA_ID, -1) ?: -1
        if (id >= 0) {
            ReminderNotificationHelper.dismissDisplayedReminder(context, id)
        }
    }
}

class ReminderAlarmReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent?) {
        if (intent == null) return
        val id = intent.getIntExtra(ReminderNotificationHelper.EXTRA_ID, -1)
        if (id < 0) return

        // Authoritative check against SharedPreferences: if the reminder was
        // cancelled, deleted, or rescheduled to a future date, consumeDueStoredEntry
        // returns null so stale PendingIntent extras can never trigger phantom alerts.
        val stored = ReminderNotificationHelper.consumeDueStoredEntry(context, id) ?: return

        ReminderNotificationHelper.showNotification(
            context = context,
            id = id,
            title = stored.title,
            body = stored.body,
            colorValue = stored.colorValue
        )
    }
}

class ReminderBootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent?) {
        val action = intent?.action ?: return
        if (
            action == Intent.ACTION_BOOT_COMPLETED ||
            action == Intent.ACTION_MY_PACKAGE_REPLACED ||
            action == "android.intent.action.QUICKBOOT_POWERON" ||
            action == "com.htc.intent.action.QUICKBOOT_POWERON"
        ) {
            ReminderNotificationHelper.rescheduleStoredRemindersOnBoot(context)
        }
    }
}
