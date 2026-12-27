import 'dart:async';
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

class _StepButton extends StatefulWidget {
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
  State<_StepButton> createState() => _StepButtonState();
}

class _StepButtonState extends State<_StepButton> {
  Timer? _repeatTimer;

  void _startRepeat() {
    if (widget.onPressed == null) return;
    _stopRepeat();
    widget.onPressed!();
    _repeatTimer = Timer.periodic(const Duration(milliseconds: 75), (_) {
      if (!mounted || widget.onPressed == null) {
        _stopRepeat();
        return;
      }
      widget.onPressed!();
    });
  }

  void _stopRepeat() {
    _repeatTimer?.cancel();
    _repeatTimer = null;
  }

  @override
  void didUpdateWidget(covariant _StepButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.onPressed == null) {
      _stopRepeat();
    }
  }

  @override
  void dispose() {
    _stopRepeat();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.tooltip,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onPressed,
        onLongPressStart: enabled ? (_) => _startRepeat() : null,
        onLongPressEnd: (_) => _stopRepeat(),
        onLongPressCancel: _stopRepeat,
        child: SizedBox(
          width: 38,
          height: 38,
          child: Center(
            child: Icon(
              widget.icon,
              size: 18,
              color: enabled ? widget.activeColor : widget.disabledColor,
            ),
          ),
        ),
      ),
    );
  }
}
