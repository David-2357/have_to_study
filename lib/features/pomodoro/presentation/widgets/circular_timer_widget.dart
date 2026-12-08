import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/theme/app_color_theme.dart';
import '../../../../l10n/l10n.dart';
import '../../domain/pomodoro_models.dart';

class CircularTimerWidget extends StatelessWidget {
  final int remainingSeconds;
  final int totalSeconds;
  final PomodoroPhase phase;
  final String? centerSubtitle;
  final double size;
  final String? customTimeStr;
  final double? customProgress;
  final Color? customColor;

  const CircularTimerWidget({
    super.key,
    required this.remainingSeconds,
    required this.totalSeconds,
    required this.phase,
    this.centerSubtitle,
    this.size = 256,
    this.customTimeStr,
    this.customProgress,
    this.customColor,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final disableMotion = MediaQuery.disableAnimationsOf(context);
    final String timeStr;
    if (customTimeStr != null) {
      timeStr = customTimeStr!;
    } else {
      final minutes = remainingSeconds ~/ 60;
      final seconds = remainingSeconds % 60;
      timeStr =
          '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }

    final progress = customProgress ??
        (totalSeconds > 0
            ? (remainingSeconds / totalSeconds).clamp(0.0, 1.0)
            : 1.0);

    final displayColor = customColor ?? phase.color;

    final l10n = context.l10n;
    return Semantics(
      label: l10n.timerSemanticLabel(
        phase.localizedLabel(l10n),
        timeStr,
        centerSubtitle != null ? ', $centerSubtitle' : '',
      ),
      child: Center(
        child: SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween<double>(end: progress),
                duration: disableMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 280),
                curve: Curves.easeOutCubic,
                builder: (context, animatedProgress, _) {
                  return CustomPaint(
                    size: Size(size, size),
                    painter: _TimerArcPainter(
                      progress: animatedProgress,
                      strokeColor: displayColor,
                      backgroundColor: colors.isDark
                          ? colors.surfaceVariant
                          : displayColor.withValues(alpha: 0.12),
                    ),
                  );
                },
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      timeStr,
                      style: TextStyle(
                        fontSize: timeStr.length > 5 ? 36 : 48,
                        fontWeight: FontWeight.w900,
                        color: colors.textPrimary,
                        letterSpacing: -1.2,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    if (centerSubtitle != null) ...[
                      const SizedBox(height: 6),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.hourglass_bottom_rounded,
                            size: 14,
                            color: colors.textSecondary,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              centerSubtitle!,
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
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TimerArcPainter extends CustomPainter {
  final double progress;
  final Color strokeColor;
  final Color backgroundColor;

  _TimerArcPainter({
    required this.progress,
    required this.strokeColor,
    required this.backgroundColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width / 2) - 14;

    final bgPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 13;
    canvas.drawCircle(center, radius, bgPaint);

    final progressPaint = Paint()
      ..color = strokeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 13
      ..strokeCap = StrokeCap.round;

    final sweepAngle = 2 * math.pi * progress.clamp(0.0, 1.0);
    if (sweepAngle > 0.001) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        sweepAngle,
        false,
        progressPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TimerArcPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.strokeColor != strokeColor ||
        oldDelegate.backgroundColor != backgroundColor;
  }
}
