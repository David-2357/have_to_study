import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_color_theme.dart';
import '../../../../core/providers.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/widgets/app_stepper.dart';

void showPomodoroQuickSettingsSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (context) => const PomodoroQuickSettingsSheet(),
  );
}

class PomodoroQuickSettingsSheet extends ConsumerWidget {
  const PomodoroQuickSettingsSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final l10n = context.l10n;
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      constraints: BoxConstraints(
        maxHeight: (MediaQuery.sizeOf(context).height -
                MediaQuery.paddingOf(context).top) *
            0.88,
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: colors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: colors.isDark
                                ? AppColors.primary.withValues(alpha: 0.22)
                                : AppColors.primaryLight,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.tune_rounded,
                            color: AppColors.primaryAdaptive(colors.isDark),
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.quickSettingsTitle,
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: colors.textPrimary,
                                ),
                              ),
                              Text(
                                l10n.quickSettingsSubtitle,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: colors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.close_rounded, color: colors.textSecondary),
                    onPressed: () => Navigator.pop(context),
                    tooltip: l10n.commonClose,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Flexible(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: colors.surfaceVariant.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: colors.border),
                      ),
                      child: Column(
                        children: [
                          _buildStepperRow(
                            context: context,
                            icon: Icons.timer_rounded,
                            iconColor: AppColors.primary,
                            title: l10n.quickSettingsFocusTitle,
                            subtitle: l10n.quickSettingsFocusSub,
                            value: l10n.commonMinutesShort(settings.focusMinutes),
                            onDecrement: settings.focusMinutes > 5
                                ? () => notifier.updateSettings(
                                      settings.copyWith(
                                        focusMinutes: settings.focusMinutes - 5,
                                      ),
                                    )
                                : null,
                            onIncrement: settings.focusMinutes < 180
                                ? () => notifier.updateSettings(
                                      settings.copyWith(
                                        focusMinutes: settings.focusMinutes + 5,
                                      ),
                                    )
                                : null,
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 10),
                            child: Divider(height: 1),
                          ),
                          _buildStepperRow(
                            context: context,
                            icon: Icons.coffee_rounded,
                            iconColor: AppColors.teal,
                            title: l10n.quickSettingsShortBreakTitle,
                            subtitle: l10n.quickSettingsShortBreakSub,
                            value: l10n.commonMinutesShort(settings.shortBreakMinutes),
                            onDecrement: settings.shortBreakMinutes > 1
                                ? () => notifier.updateSettings(
                                      settings.copyWith(
                                        shortBreakMinutes:
                                            settings.shortBreakMinutes - 1,
                                      ),
                                    )
                                : null,
                            onIncrement: settings.shortBreakMinutes < 60
                                ? () => notifier.updateSettings(
                                      settings.copyWith(
                                        shortBreakMinutes:
                                            settings.shortBreakMinutes + 1,
                                      ),
                                    )
                                : null,
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 10),
                            child: Divider(height: 1),
                          ),
                          _buildStepperRow(
                            context: context,
                            icon: Icons.weekend_rounded,
                            iconColor: AppColors.info,
                            title: l10n.quickSettingsLongBreakTitle,
                            subtitle: l10n.quickSettingsLongBreakSub,
                            value: l10n.commonMinutesShort(settings.longBreakMinutes),
                            onDecrement: settings.longBreakMinutes > 5
                                ? () => notifier.updateSettings(
                                      settings.copyWith(
                                        longBreakMinutes:
                                            settings.longBreakMinutes - 5,
                                      ),
                                    )
                                : null,
                            onIncrement: settings.longBreakMinutes < 120
                                ? () => notifier.updateSettings(
                                      settings.copyWith(
                                        longBreakMinutes:
                                            settings.longBreakMinutes + 5,
                                      ),
                                    )
                                : null,
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 10),
                            child: Divider(height: 1),
                          ),
                          _buildStepperRow(
                            context: context,
                            icon: Icons.repeat_rounded,
                            iconColor: AppColors.purple,
                            title: l10n.quickSettingsCyclesTitle,
                            subtitle: l10n.quickSettingsCyclesSub,
                            value: '${settings.cyclesBeforeLongBreak}',
                            onDecrement: settings.cyclesBeforeLongBreak > 1
                                ? () => notifier.updateSettings(
                                      settings.copyWith(
                                        cyclesBeforeLongBreak:
                                            settings.cyclesBeforeLongBreak - 1,
                                      ),
                                    )
                                : null,
                            onIncrement: settings.cyclesBeforeLongBreak < 16
                                ? () => notifier.updateSettings(
                                      settings.copyWith(
                                        cyclesBeforeLongBreak:
                                            settings.cyclesBeforeLongBreak + 1,
                                      ),
                                    )
                                : null,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: colors.surfaceVariant.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: colors.border),
                      ),
                      child: Column(
                        children: [
                          _buildSwitchRow(
                            context: context,
                            title: l10n.quickSettingsAutoBreaksTitle,
                            subtitle: l10n.quickSettingsAutoBreaksSub,
                            value: settings.autoStartBreaks,
                            onChanged: (val) => notifier.updateSettings(
                              settings.copyWith(autoStartBreaks: val),
                            ),
                          ),
                          const Divider(height: 16),
                          _buildSwitchRow(
                            context: context,
                            title: l10n.quickSettingsAutoFocusTitle,
                            subtitle: l10n.quickSettingsAutoFocusSub,
                            value: settings.autoStartFocus,
                            onChanged: (val) => notifier.updateSettings(
                              settings.copyWith(autoStartFocus: val),
                            ),
                          ),
                          const Divider(height: 16),
                          _buildSwitchRow(
                            context: context,
                            title: l10n.quickSettingsKeepAwakeTitle,
                            subtitle: l10n.quickSettingsKeepAwakeSub,
                            value: settings.preventScreenLock,
                            onChanged: (val) => notifier.updateSettings(
                              settings.copyWith(preventScreenLock: val),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                10,
                20,
                bottomInset > 0 ? bottomInset + 10 : 12,
              ),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(l10n.commonDone),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepperRow({
    required BuildContext context,
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required String value,
    required VoidCallback? onDecrement,
    required VoidCallback? onIncrement,
  }) {
    final colors = context.colors;

    return LayoutBuilder(
      builder: (context, constraints) {
        final hideIcon = constraints.maxWidth < 280;
        return Row(
          children: [
            if (!hideIcon) ...[
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: colors.isDark ? 0.2 : 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: iconColor, size: 18),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: colors.textPrimary,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 11,
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            AppStepper(
              valueLabel: value,
              onDecrement: onDecrement,
              onIncrement: onIncrement,
            ),
          ],
        );
      },
    );
  }

  Widget _buildSwitchRow({
    required BuildContext context,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    final colors = context.colors;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 11,
                  color: colors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        Switch(
          value: value,
          activeThumbColor: Colors.white,
          activeTrackColor: AppColors.primary,
          onChanged: onChanged,
        ),
      ],
    );
  }
}
