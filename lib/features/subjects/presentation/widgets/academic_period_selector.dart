import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_color_theme.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/utils/time_utils.dart';

class AcademicPeriodSelector extends StatelessWidget {
  final bool isAnnual;
  final DateTime startDate;
  final DateTime endDate;
  final void Function(DateTime startDate, DateTime endDate) onPeriodChanged;
  final bool showLabel;

  const AcademicPeriodSelector({
    super.key,
    required this.isAnnual,
    required this.startDate,
    required this.endDate,
    required this.onPeriodChanged,
    this.showLabel = true,
  });

  void _step(int delta) {
    HapticFeedback.selectionClick();
    final targetOffset = TimeUtils.stepAcademicPeriodOffset(
      isAnnual: isAnnual,
      startDate: startDate,
      endDate: endDate,
      delta: delta,
    );
    final period = TimeUtils.academicPeriodForOffset(
      isAnnual: isAnnual,
      offset: targetOffset,
    );
    onPeriodChanged(period.startDate, period.endDate);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final disableMotion = MediaQuery.disableAnimationsOf(context);
    final match = TimeUtils.matchAcademicPeriod(
      isAnnual: isAnnual,
      startDate: startDate,
      endDate: endDate,
    );
    final matchedOffset = match.matchedOffset;
    final minOff = TimeUtils.minAcademicPeriodOffset(isAnnual: isAnnual);
    final maxOff = TimeUtils.maxAcademicPeriodOffset(isAnnual: isAnnual);

    final canStepBack = matchedOffset == null || matchedOffset > minOff;
    final canStepForward = matchedOffset == null || matchedOffset < maxOff;
    final label = TimeUtils.localizedAcademicPeriodLabel(
      l10n: l10n,
      isAnnual: isAnnual,
      offset: matchedOffset,
    );
    final isCustom = matchedOffset == null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showLabel) ...[
          Text(
            l10n.createSubjectPeriodSectionLabel,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
        ],
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          decoration: BoxDecoration(
            color: colors.surfaceVariant,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: colors.border),
          ),
          child: Row(
            children: [
              _PeriodNavButton(
                icon: Icons.chevron_left_rounded,
                semanticLabel: l10n.createSubjectPeriodPrevTooltip,
                onTap: canStepBack ? () => _step(-1) : null,
                colors: colors,
              ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: disableMotion
                      ? Duration.zero
                      : const Duration(milliseconds: 180),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  child: Padding(
                    key: ValueKey(
                      '${isAnnual ? 'y' : 's'}_${matchedOffset ?? 'custom'}',
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 6,
                    ),
                    child: Text(
                      label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        height: 1.2,
                        color: isCustom
                            ? AppColors.primaryAdaptive(colors.isDark)
                            : colors.textPrimary,
                      ),
                    ),
                  ),
                ),
              ),
              _PeriodNavButton(
                icon: Icons.chevron_right_rounded,
                semanticLabel: l10n.createSubjectPeriodNextTooltip,
                onTap: canStepForward ? () => _step(1) : null,
                colors: colors,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PeriodNavButton extends StatelessWidget {
  final IconData icon;
  final String semanticLabel;
  final VoidCallback? onTap;
  final AppColorTheme colors;

  const _PeriodNavButton({
    required this.icon,
    required this.semanticLabel,
    required this.onTap,
    required this.colors,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: semanticLabel,
      child: Tooltip(
        message: semanticLabel,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              width: 44,
              height: 40,
              child: Icon(
                icon,
                size: 22,
                color: enabled ? colors.textPrimary : colors.textMuted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
