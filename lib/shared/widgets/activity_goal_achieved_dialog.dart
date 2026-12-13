import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/theme/app_color_theme.dart';
import '../../core/theme/app_colors.dart';
import '../../l10n/l10n.dart';
import '../utils/time_utils.dart';

class ActivityGoalAchievedDialog extends StatelessWidget {
  final GoalAchievedPrompt prompt;
  final String? subjectName;
  final Color? subjectColor;

  const ActivityGoalAchievedDialog({
    super.key,
    required this.prompt,
    this.subjectName,
    this.subjectColor,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final goalText =
        TimeUtils.formatDurationHoursMinutes(prompt.targetMinutes * 60);
    final studiedText =
        TimeUtils.formatDurationHoursMinutes(prompt.dedicatedSeconds);

    return AlertDialog(
      backgroundColor: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: colors.border),
      ),
      contentPadding: const EdgeInsets.fromLTRB(22, 22, 22, 16),
      actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppColors.success.withValues(
                alpha: colors.isDark ? 0.22 : 0.14,
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(
              Icons.emoji_events_rounded,
              color: AppColors.success,
              size: 28,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.goalAchievedDialogTitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.goalAchievedDialogBody(goalText, prompt.eventTitle),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.5,
              height: 1.4,
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: colors.surfaceVariant,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: colors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (subjectName != null && subjectName!.trim().isNotEmpty) ...[
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: subjectColor ?? AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          subjectName!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                ],
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        prompt.eventTitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.success.withValues(
                          alpha: colors.isDark ? 0.22 : 0.14,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '$studiedText / $goalText',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.success,
                          fontFeatures: [FontFeature.tabularFigures()],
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
      actions: [
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => Navigator.of(context).pop(false),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 44),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
                child: Text(
                  l10n.goalAchievedKeepPendingBtn,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(0, 44),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
                child: Text(
                  l10n.goalAchievedMarkCompletedBtn,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class GlobalGoalAchievedListener extends ConsumerStatefulWidget {
  final GlobalKey<NavigatorState> navigatorKey;
  final Widget child;

  const GlobalGoalAchievedListener({
    super.key,
    required this.navigatorKey,
    required this.child,
  });

  @override
  ConsumerState<GlobalGoalAchievedListener> createState() =>
      _GlobalGoalAchievedListenerState();
}

class _GlobalGoalAchievedListenerState
    extends ConsumerState<GlobalGoalAchievedListener>
    with WidgetsBindingObserver {
  bool _isDialogVisible = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _maybeShowNextPrompt();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _maybeShowNextPrompt();
    }
  }

  void _maybeShowNextPrompt() {
    if (_isDialogVisible || !mounted) return;
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    if (lifecycle != null && lifecycle != AppLifecycleState.resumed) {
      return;
    }

    final prompts = ref.read(goalAchievedPromptsProvider);
    if (prompts.isEmpty) return;

    final prompt = prompts.first;
    final events = ref.read(academicEventsProvider);
    final currentEvent =
        events.where((e) => e.id == prompt.eventId).firstOrNull;
    if (currentEvent == null || currentEvent.isCompleted) {
      ref.read(goalAchievedPromptsProvider.notifier).dismiss(prompt.eventId);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _maybeShowNextPrompt();
      });
      return;
    }

    final navContext = widget.navigatorKey.currentContext;
    if (navContext == null || !navContext.mounted) return;

    _isDialogVisible = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final activeCtx = widget.navigatorKey.currentContext;
      if (!mounted || activeCtx == null || !activeCtx.mounted) {
        _isDialogVisible = false;
        return;
      }

      final subjects = ref.read(subjectsProvider);
      final subject =
          subjects.where((s) => s.id == currentEvent.subjectId).firstOrNull;
      final isDark = Theme.of(activeCtx).brightness == Brightness.dark;

      bool? shouldComplete;
      try {
        HapticFeedback.mediumImpact();
        shouldComplete = await showDialog<bool>(
          context: activeCtx,
          barrierDismissible: true,
          builder: (dialogCtx) => ActivityGoalAchievedDialog(
            prompt: prompt,
            subjectName: subject?.name,
            subjectColor: subject?.displayColor(isDark),
          ),
        );
      } finally {
        if (mounted) {
          ref
              .read(goalAchievedPromptsProvider.notifier)
              .dismiss(prompt.eventId);
        }
        _isDialogVisible = false;
      }

      if (!mounted) return;
      if (shouldComplete == true) {
        await ref
            .read(academicEventsProvider.notifier)
            .setCompleted(prompt.eventId, true);
      }

      if (mounted && ref.read(goalAchievedPromptsProvider).isNotEmpty) {
        _maybeShowNextPrompt();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<List<GoalAchievedPrompt>>(goalAchievedPromptsProvider, (_, next) {
      if (next.isNotEmpty) {
        _maybeShowNextPrompt();
      }
    });
    return widget.child;
  }
}
