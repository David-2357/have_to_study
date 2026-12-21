import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_color_theme.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/l10n.dart';
import '../application/local_cast_notifier.dart';

void showLocalCastSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const LocalCastSheet(),
  );
}

class LocalCastActionButton extends ConsumerWidget {
  const LocalCastActionButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cast = ref.watch(localCastProvider);
    final colors = context.colors;
    final hasConnected = cast.connectedCount > 0;
    final activeColor = hasConnected
        ? (colors.isDark ? AppColors.tealOnDark : AppColors.teal)
        : AppColors.primaryAdaptive(colors.isDark);

    return IconButton(
      tooltip: context.l10n.localCastTooltip,
      onPressed: () => showLocalCastSheet(context),
      icon: Stack(
        clipBehavior: Clip.none,
        children: [
          Icon(
            cast.isRunning
                ? Icons.cast_connected_rounded
                : Icons.cast_rounded,
            color: cast.isRunning ? activeColor : null,
          ),
          if (hasConnected)
            Positioned(
              right: -2,
              top: -2,
              child: Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: colors.isDark
                      ? AppColors.successOnDark
                      : AppColors.success,
                  shape: BoxShape.circle,
                  border: Border.all(color: colors.background, width: 1.5),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class LocalCastSheet extends ConsumerWidget {
  const LocalCastSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final l10n = context.l10n;
    final cast = ref.watch(localCastProvider);
    final notifier = ref.read(localCastProvider.notifier);
    final accent = AppColors.primaryAdaptive(colors.isDark);
    final successColor =
        colors.isDark ? AppColors.successOnDark : AppColors.success;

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
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: colors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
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
                      cast.isRunning
                          ? Icons.cast_connected_rounded
                          : Icons.cast_rounded,
                      color: accent,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.localCastTitle,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: colors.textPrimary,
                          ),
                        ),
                        Text(
                          l10n.localCastSubtitle,
                          style: TextStyle(
                            fontSize: 12,
                            color: colors.textSecondary,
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
              const SizedBox(height: 18),

              if (cast.errorMessage != null) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.danger.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.danger.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.wifi_off_rounded,
                        color: AppColors.danger,
                        size: 18,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          cast.errorMessage!,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: colors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
              ],

              if (!cast.isRunning) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: colors.surfaceVariant,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: colors.border),
                  ),
                  child: Text(
                    l10n.localCastInactiveDesc,
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.45,
                      color: colors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: cast.isStarting
                        ? null
                        : () async {
                            HapticFeedback.lightImpact();
                            await notifier.startServer();
                          },
                    icon: const Icon(Icons.cast_rounded, size: 20),
                    label: Text(l10n.localCastStartBtn),
                  ),
                ),
              ] else ...[
                // 1. Web Address Card
                Text(
                  l10n.localCastUrlLabel,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.4,
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: colors.surfaceVariant,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: colors.border),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.language_rounded, size: 18, color: accent),
                      const SizedBox(width: 10),
                      Expanded(
                        child: SelectableText(
                          cast.serverUrl ?? '',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: colors.textPrimary,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: l10n.localCastCopyUrlTooltip,
                        visualDensity: VisualDensity.compact,
                        onPressed: () {
                          final url = cast.serverUrl;
                          if (url == null) return;
                          Clipboard.setData(ClipboardData(text: url));
                          HapticFeedback.selectionClick();
                          ScaffoldMessenger.maybeOf(context)
                            ?..hideCurrentSnackBar()
                            ..showSnackBar(
                              SnackBar(
                                content: Text(l10n.localCastUrlCopied),
                                duration: const Duration(seconds: 2),
                              ),
                            );
                        },
                        icon: Icon(
                          Icons.copy_rounded,
                          size: 18,
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // 2. Pairing PIN Card
                Text(
                  l10n.localCastPinLabel,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.4,
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: colors.surfaceVariant,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: colors.border),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.lock_outline_rounded, size: 18, color: accent),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _formatPinDisplay(cast.pairingPin ?? ''),
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 4,
                            color: colors.textPrimary,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: l10n.localCastRotatePinTooltip,
                        onPressed: () async {
                          HapticFeedback.lightImpact();
                          await notifier.regeneratePin();
                        },
                        icon: Icon(
                          Icons.refresh_rounded,
                          size: 20,
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // 3. Paired Devices
                Text(
                  l10n.localCastPairedDevicesLabel(cast.pairedClients.length),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.4,
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                if (cast.pairedClients.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: colors.surfaceVariant,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: colors.border),
                    ),
                    child: Text(
                      l10n.localCastNoDevicesYet,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: colors.textSecondary,
                      ),
                    ),
                  )
                else
                  Container(
                    decoration: BoxDecoration(
                      color: colors.surfaceVariant,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: colors.border),
                    ),
                    child: Column(
                      children: [
                        for (var i = 0; i < cast.pairedClients.length; i++) ...[
                          if (i > 0) const Divider(height: 1),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: cast.pairedClients[i].isConnected
                                        ? successColor
                                        : colors.textMuted,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        cast.pairedClients[i].deviceName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w700,
                                          color: colors.textPrimary,
                                        ),
                                      ),
                                      Text(
                                        '${cast.pairedClients[i].remoteIp} · ${cast.pairedClients[i].isConnected ? l10n.localCastConnectedBadge : l10n.localCastOfflineBadge}',
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          color: colors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  tooltip: l10n.localCastRevokeTooltip,
                                  visualDensity: VisualDensity.compact,
                                  onPressed: () {
                                    HapticFeedback.lightImpact();
                                    notifier.disconnectClient(
                                      cast.pairedClients[i].id,
                                    );
                                  },
                                  icon: const Icon(
                                    Icons.link_off_rounded,
                                    size: 18,
                                    color: AppColors.danger,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      HapticFeedback.lightImpact();
                      await notifier.stopServer();
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.danger,
                      side: BorderSide(
                        color: AppColors.danger.withValues(alpha: 0.45),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 13),
                    ),
                    icon: const Icon(Icons.stop_circle_outlined, size: 19),
                    label: Text(l10n.localCastStopBtn),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _formatPinDisplay(String pin) {
    if (pin.length != 6) return pin;
    return '${pin.substring(0, 3)} ${pin.substring(3)}';
  }
}
