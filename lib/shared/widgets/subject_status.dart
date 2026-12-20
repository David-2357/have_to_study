import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_color_theme.dart';
import '../../core/theme/app_colors.dart';
import '../../features/subjects/domain/subject_model.dart';
import '../../l10n/l10n.dart';
import 'app_chip.dart';

/// The five mutually exclusive lifecycle states of a subject.
///
/// Precedence mirrors the user's mental model: manual decisions (passed,
/// inactive) override date-driven states (upcoming, ended, active).
enum SubjectStatus { active, upcoming, ended, inactive, passed }

extension SubjectStatusResolver on SubjectModel {
  SubjectStatus get status {
    if (isPassed) return SubjectStatus.passed;
    if (isArchived) return SubjectStatus.inactive;
    if (isUpcoming) return SubjectStatus.upcoming;
    if (isExpired) return SubjectStatus.ended;
    return SubjectStatus.active;
  }
}

/// Shared visual language for subject states so Studies, Subject detail and
/// Course closure always show the same icon, color, surface tint and wording.
extension SubjectStatusStyle on SubjectStatus {
  IconData get icon {
    switch (this) {
      case SubjectStatus.active:
        return Icons.play_circle_outline_rounded;
      case SubjectStatus.upcoming:
        return Icons.schedule_rounded;
      case SubjectStatus.ended:
        return Icons.pending_actions_rounded;
      case SubjectStatus.inactive:
        return Icons.pause_circle_outline_rounded;
      case SubjectStatus.passed:
        return Icons.verified_rounded;
    }
  }

  AppChipVariant get chipVariant {
    switch (this) {
      case SubjectStatus.active:
        return AppChipVariant.primary;
      case SubjectStatus.upcoming:
        return AppChipVariant.info;
      case SubjectStatus.ended:
        return AppChipVariant.warning;
      case SubjectStatus.inactive:
        return AppChipVariant.neutral;
      case SubjectStatus.passed:
        return AppChipVariant.success;
    }
  }

  /// Foreground accent for headers, captions and icons.
  Color accent(AppColorTheme colors) {
    switch (this) {
      case SubjectStatus.active:
        return AppColors.primaryAdaptive(colors.isDark);
      case SubjectStatus.upcoming:
        return colors.isDark ? AppColors.indigoOnDark : AppColors.indigo;
      case SubjectStatus.ended:
        return AppColors.warningAdaptive(colors.isDark);
      case SubjectStatus.inactive:
        return colors.textSecondary;
      case SubjectStatus.passed:
        return AppColors.successAdaptive(colors.isDark);
    }
  }

  /// Subtle tinted background for state callout containers and banners.
  Color containerBg(AppColorTheme colors) {
    switch (this) {
      case SubjectStatus.active:
        return colors.isDark
            ? AppColors.primary.withValues(alpha: 0.16)
            : AppColors.primaryLight;
      case SubjectStatus.upcoming:
        return colors.isDark
            ? AppColors.indigo.withValues(alpha: 0.18)
            : AppColors.indigoLight;
      case SubjectStatus.ended:
        return colors.isDark
            ? AppColors.warning.withValues(alpha: 0.16)
            : AppColors.warningLight;
      case SubjectStatus.inactive:
        return colors.surfaceVariant;
      case SubjectStatus.passed:
        return colors.isDark
            ? AppColors.success.withValues(alpha: 0.16)
            : AppColors.successLight;
    }
  }

  /// Border stroke paired with [containerBg].
  Color containerBorder(AppColorTheme colors) {
    if (this == SubjectStatus.inactive) {
      return colors.border;
    }
    return accent(colors).withValues(alpha: colors.isDark ? 0.40 : 0.35);
  }

  /// Short, canonical state badge text used by chips across all screens.
  String label(AppLocalizations l10n, SubjectModel subject) {
    switch (this) {
      case SubjectStatus.active:
        return l10n.subjectStatusActiveShort;
      case SubjectStatus.upcoming:
        return subject.localizedUpcomingLabel(l10n);
      case SubjectStatus.ended:
        return l10n.studiesStatusEnded;
      case SubjectStatus.inactive:
        return l10n.studiesStatusPaused;
      case SubjectStatus.passed:
        return l10n.studiesStatusPassed;
    }
  }

  /// Canonical state family title (without dynamic "In 2 years" sub-labels).
  String familyTitle(AppLocalizations l10n) {
    switch (this) {
      case SubjectStatus.active:
        return l10n.subjectStatusActiveShort;
      case SubjectStatus.upcoming:
        return l10n.subjectStatusFamilyUpcoming;
      case SubjectStatus.ended:
        return l10n.studiesStatusEnded;
      case SubjectStatus.inactive:
        return l10n.studiesStatusPaused;
      case SubjectStatus.passed:
        return l10n.studiesStatusPassed;
    }
  }

  /// Plain-language explanation of how this state affects timers, tasks and alerts.
  String description(AppLocalizations l10n) {
    switch (this) {
      case SubjectStatus.active:
        return l10n.subjectStatusDescActive;
      case SubjectStatus.upcoming:
        return l10n.subjectStatusDescUpcoming;
      case SubjectStatus.ended:
        return l10n.subjectStatusDescEnded;
      case SubjectStatus.inactive:
        return l10n.subjectStatusDescInactive;
      case SubjectStatus.passed:
        return l10n.subjectStatusDescPassed;
    }
  }
}

/// Interactive bottom sheet explaining the subject's current lifecycle state
/// and letting the student switch states or edit term dates directly.
Future<void> showSubjectStatusSheet({
  required BuildContext context,
  required SubjectModel subject,
  required Future<void> Function() onSetActive,
  required Future<void> Function() onSetPassed,
  required Future<void> Function() onSetInactive,
  required VoidCallback onEditDates,
  VoidCallback? onResolveEnded,
}) {
  HapticFeedback.selectionClick();
  final colors = context.colors;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: colors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetCtx) {
      final sheetColors = sheetCtx.colors;
      final l10n = sheetCtx.l10n;
      final current = subject.status;

      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: sheetColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    l10n.subjectStatusSheetTitle,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: sheetColors.textPrimary,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: l10n.commonClose,
                  onPressed: () => Navigator.of(sheetCtx).pop(),
                  icon: Icon(
                    Icons.close_rounded,
                    color: sheetColors.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // If currently date-driven (Upcoming or Ended), surface its status card first
            if (current == SubjectStatus.upcoming ||
                current == SubjectStatus.ended) ...[
              _StatusOptionTile(
                status: current,
                badgeLabel: current.label(l10n, subject),
                isSelected: true,
                onTap: () {
                  Navigator.of(sheetCtx).pop();
                  if (current == SubjectStatus.ended &&
                      onResolveEnded != null) {
                    onResolveEnded();
                  } else {
                    onEditDates();
                  }
                },
              ),
              const SizedBox(height: 10),
            ],

            // Manual lifecycle choices: Active, Passed, Inactive
            _StatusOptionTile(
              status: SubjectStatus.active,
              isSelected: current == SubjectStatus.active,
              onTap: () async {
                Navigator.of(sheetCtx).pop();
                if (current == SubjectStatus.active) return;
                if (current == SubjectStatus.upcoming ||
                    current == SubjectStatus.ended) {
                  onEditDates();
                } else {
                  await onSetActive();
                }
              },
            ),
            const SizedBox(height: 10),
            _StatusOptionTile(
              status: SubjectStatus.passed,
              isSelected: current == SubjectStatus.passed,
              onTap: () async {
                Navigator.of(sheetCtx).pop();
                if (current != SubjectStatus.passed) {
                  await onSetPassed();
                }
              },
            ),
            const SizedBox(height: 10),
            _StatusOptionTile(
              status: SubjectStatus.inactive,
              isSelected: current == SubjectStatus.inactive,
              onTap: () async {
                Navigator.of(sheetCtx).pop();
                if (current != SubjectStatus.inactive) {
                  await onSetInactive();
                }
              },
            ),

            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: sheetColors.surfaceVariant,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: sheetColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.event_note_rounded,
                        size: 16,
                        color: sheetColors.textSecondary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l10n.subjectStatusSheetAutoNote,
                          style: TextStyle(
                            fontSize: 12,
                            color: sheetColors.textSecondary,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () {
                          Navigator.of(sheetCtx).pop();
                          onEditDates();
                        },
                        icon: const Icon(Icons.edit_calendar_rounded, size: 15),
                        label: Text(l10n.subjectStatusActionEditDates),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: sheetColors.textPrimary,
                          side: BorderSide(color: sheetColors.border),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          minimumSize: const Size(0, 36),
                          textStyle: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      if (current == SubjectStatus.ended &&
                          onResolveEnded != null)
                        ElevatedButton.icon(
                          onPressed: () {
                            Navigator.of(sheetCtx).pop();
                            onResolveEnded();
                          },
                          icon: const Icon(Icons.tune_rounded, size: 15),
                          label: Text(l10n.subjectStatusActionResolve),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            minimumSize: const Size(0, 36),
                            textStyle: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
}

class _StatusOptionTile extends StatelessWidget {
  final SubjectStatus status;
  final String? badgeLabel;
  final bool isSelected;
  final VoidCallback onTap;

  const _StatusOptionTile({
    required this.status,
    required this.isSelected,
    required this.onTap,
    this.badgeLabel,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final accent = status.accent(colors);

    return Semantics(
      button: true,
      selected: isSelected,
      label: status.familyTitle(l10n),
      child: Material(
        color: isSelected ? status.containerBg(colors) : colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: isSelected ? status.containerBorder(colors) : colors.border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? colors.surface.withValues(
                            alpha: colors.isDark ? 0.55 : 0.85,
                          )
                        : colors.surfaceVariant,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(status.icon, size: 19, color: accent),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            status.familyTitle(l10n),
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: colors.textPrimary,
                            ),
                          ),
                          if (badgeLabel != null &&
                              badgeLabel != status.familyTitle(l10n))
                            AppChip(
                              label: badgeLabel!,
                              variant: status.chipVariant,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              borderRadius: BorderRadius.circular(6),
                              textStyle: const TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        status.description(l10n),
                        style: TextStyle(
                          fontSize: 12,
                          color: colors.textSecondary,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
                if (isSelected) ...[
                  const SizedBox(width: 8),
                  Icon(
                    Icons.check_circle_rounded,
                    size: 20,
                    color: status == SubjectStatus.inactive
                        ? colors.textPrimary
                        : accent,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
