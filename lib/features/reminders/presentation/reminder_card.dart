import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_color_theme.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/utils/time_utils.dart';
import '../../subjects/domain/subject_model.dart';
import '../domain/reminder_model.dart';

class ReminderCard extends ConsumerWidget {
  final ReminderModel reminder;
  final SubjectModel? subject;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const ReminderCard({
    super.key,
    required this.reminder,
    this.subject,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final l10n = context.l10n;
    final accent = AppColors.warningAdaptive(colors.isDark);
    final dangerAdaptive = AppColors.dangerAdaptive(colors.isDark);
    final settings = ref.watch(settingsProvider);
    final notificationHour = settings.reminderNotificationHour;

    final dayBeforeTime = NotificationService.computeReminderNotificationTime(
      reminder.date,
      hour: notificationHour,
    );
    final sameDayTime = NotificationService.computeReminderSameDayNotificationTime(
      reminder.date,
      hour: notificationHour,
    );

    final String? alertLabel;
    if (dayBeforeTime != null) {
      final timeStr = TimeUtils.formatTime(
        dayBeforeTime,
        use24Hour: settings.use24HourFormat,
        locale: l10n.localeName,
      );
      alertLabel = l10n.reminderAlertDayBeforeAt(timeStr);
    } else if (sameDayTime != null) {
      final timeStr = TimeUtils.formatTime(
        sameDayTime,
        use24Hour: settings.use24HourFormat,
        locale: l10n.localeName,
      );
      alertLabel = l10n.reminderAlertSameDayAt(timeStr);
    } else {
      alertLabel = null;
    }

    final hasMetadata = subject != null || alertLabel != null;
    final cardBg = colors.isDark
        ? Color.alphaBlend(
            AppColors.warning.withValues(alpha: 0.11),
            colors.surface,
          )
        : Color.alphaBlend(
            AppColors.warningLight.withValues(alpha: 0.32),
            colors.surface,
          );
    final cardBorder = colors.isDark
        ? accent.withValues(alpha: 0.28)
        : AppColors.warning.withValues(alpha: 0.20);

    return Material(
      color: cardBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: cardBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onEdit,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.notifications_active_outlined,
                          size: 16,
                          color: accent,
                        ),
                        const SizedBox(width: 7),
                        Expanded(
                          child: Text(
                            reminder.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: colors.textPrimary,
                              height: 1.24,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (hasMetadata) ...[
                      const SizedBox(height: 5),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (subject != null)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 7,
                                  height: 7,
                                  decoration: BoxDecoration(
                                    color: subject!.displayColor(colors.isDark),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 5),
                                Flexible(
                                  child: Text(
                                    subject!.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: colors.textSecondary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          if (subject != null && alertLabel != null)
                            Text(
                              '·',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: colors.textMuted,
                              ),
                            ),
                          if (alertLabel != null)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.schedule_rounded,
                                  size: 12.5,
                                  color: colors.textMuted,
                                ),
                                const SizedBox(width: 3.5),
                                Flexible(
                                  child: Text(
                                    alertLabel,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: colors.textSecondary,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              IconButton(
                tooltip: l10n.commonEdit,
                visualDensity: VisualDensity.compact,
                constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                padding: EdgeInsets.zero,
                onPressed: onEdit,
                icon: Icon(
                  Icons.edit_outlined,
                  size: 17,
                  color: colors.textSecondary,
                ),
              ),
              IconButton(
                tooltip: l10n.commonDelete,
                visualDensity: VisualDensity.compact,
                constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                padding: EdgeInsets.zero,
                onPressed: onDelete,
                icon: Icon(
                  Icons.delete_outline_rounded,
                  size: 17,
                  color: dangerAdaptive,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
