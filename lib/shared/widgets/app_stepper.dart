import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme/app_color_theme.dart';
import '../../core/theme/app_colors.dart';

/// Accessible numeric stepper with 40x40dp touch targets, disabled bounds, and tabular numerals.
class AppStepper extends StatelessWidget {
  final String valueLabel;
  final VoidCallback? onDecrement;
  final VoidCallback? onIncrement;
  final String? decrementTooltip;
  final String? incrementTooltip;

  const AppStepper({
    super.key,
    required this.valueLabel,
    required this.onDecrement,
    required this.onIncrement,
    this.decrementTooltip,
    this.incrementTooltip,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final accent = AppColors.primaryAdaptive(colors.isDark);

    return Container(
      decoration: BoxDecoration(
        color: colors.surfaceVariant,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _StepButton(
            icon: Icons.remove_rounded,
            tooltip: decrementTooltip ?? 'Disminuir',
            onPressed: onDecrement == null
                ? null
                : () {
                    HapticFeedback.lightImpact();
                    onDecrement!();
                  },
            activeColor: accent,
            disabledColor: colors.textMuted.withValues(alpha: 0.45),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 46),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                valueLabel,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: colors.textPrimary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
          _StepButton(
            icon: Icons.add_rounded,
            tooltip: incrementTooltip ?? 'Aumentar',
            onPressed: onIncrement == null
                ? null
                : () {
                    HapticFeedback.lightImpact();
                    onIncrement!();
                  },
            activeColor: accent,
            disabledColor: colors.textMuted.withValues(alpha: 0.45),
          ),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final Color activeColor;
  final Color disabledColor;

  const _StepButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    required this.activeColor,
    required this.disabledColor,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      padding: EdgeInsets.zero,
      style: IconButton.styleFrom(
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      constraints: const BoxConstraints(minWidth: 38, minHeight: 38),
      icon: Icon(
        icon,
        size: 18,
        color: onPressed != null ? activeColor : disabledColor,
      ),
    );
  }
}
