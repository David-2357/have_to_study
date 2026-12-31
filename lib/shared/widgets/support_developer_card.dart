import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_color_theme.dart';
import '../../core/theme/app_colors.dart';
import '../../l10n/l10n.dart';

/// Shared Buy Me a Coffee URL, public support email, and developer assets.
abstract final class DeveloperSupportInfo {
  static const String developerName = 'David2357';
  static const String avatarAsset = 'assets/images/developer_david2357.jpg';
  static const String buyMeACoffeeUrl = 'https://buymeacoffee.com/david2357';
  static const String supportEmail = 'david2357.support@gmail.com';
}

/// Opens the developer's Buy Me a Coffee page in an external browser,
/// falling back to copying the URL to the clipboard with a clear confirmation.
Future<void> launchBuyMeACoffeeUrl(BuildContext context) async {
  HapticFeedback.lightImpact();
  final uri = Uri.parse(DeveloperSupportInfo.buyMeACoffeeUrl);
  var launched = false;
  try {
    launched = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );
  } catch (_) {
    launched = false;
  }

  if (!launched && context.mounted) {
    await copyBuyMeACoffeeUrl(context);
  }
}

/// Copies the Buy Me a Coffee link to the clipboard and shows a snackbar.
Future<void> copyBuyMeACoffeeUrl(BuildContext context) async {
  HapticFeedback.selectionClick();
  await Clipboard.setData(
    const ClipboardData(text: DeveloperSupportInfo.buyMeACoffeeUrl),
  );
  if (!context.mounted) return;
  final messenger = ScaffoldMessenger.maybeOf(context);
  messenger
    ?..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(context.l10n.settingsDevLinkCopied),
        behavior: SnackBarBehavior.floating,
      ),
    );
}

/// Full developer identity & support card used in Settings and the Support sheet.
class SupportDeveloperCard extends StatefulWidget {
  final bool embeddedInSheet;

  const SupportDeveloperCard({
    super.key,
    this.embeddedInSheet = false,
  });

  @override
  State<SupportDeveloperCard> createState() => _SupportDeveloperCardState();
}

class _SupportDeveloperCardState extends State<SupportDeveloperCard> {
  bool _justCopied = false;
  Timer? _copyResetTimer;

  @override
  void dispose() {
    _copyResetTimer?.cancel();
    super.dispose();
  }

  Future<void> _handleCopyLink() async {
    await copyBuyMeACoffeeUrl(context);
    if (!mounted) return;
    _copyResetTimer?.cancel();
    setState(() => _justCopied = true);
    _copyResetTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() => _justCopied = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final primaryAdaptive = AppColors.primaryAdaptive(colors.isDark);
    final successAdaptive = AppColors.successAdaptive(colors.isDark);
    final subtleDividerColor =
        colors.border.withValues(alpha: colors.isDark ? 0.6 : 0.75);

    Widget buildPillarColumn(String label, IconData icon) {
      return Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 16,
                color: colors.textSecondary,
              ),
              const SizedBox(height: 5),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: colors.textSecondary,
                  height: 1.25,
                ),
              ),
            ],
          ),
        ),
      );
    }

    Widget buildVerticalHairline() => Container(
          width: 1,
          height: 28,
          color: subtleDividerColor,
        );

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // 1. Developer Identity Header (compact, vertically centered)
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: colors.border),
              ),
              clipBehavior: Clip.antiAlias,
              child: Image.asset(
                DeveloperSupportInfo.avatarAsset,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    DeveloperSupportInfo.developerName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: colors.textPrimary,
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l10n.settingsDevBadgeIndie,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: primaryAdaptive,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        // Full-width bio
        Text(
          l10n.settingsDevBio,
          style: TextStyle(
            fontSize: 13,
            color: colors.textSecondary,
            height: 1.45,
          ),
        ),

        const SizedBox(height: 14),

        // 2. Balanced 3-Column Trust Pillars (no chips, no wrapping dots)
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            buildPillarColumn(
              l10n.settingsDevPillarFree,
              Icons.favorite_outline_rounded,
            ),
            buildVerticalHairline(),
            buildPillarColumn(
              l10n.settingsDevPillarNoAds,
              Icons.block_rounded,
            ),
            buildVerticalHairline(),
            buildPillarColumn(
              l10n.settingsDevPillarOffline,
              Icons.shield_outlined,
            ),
          ],
        ),

        const SizedBox(height: 14),
        Divider(
          height: 1,
          thickness: 1,
          color: subtleDividerColor,
        ),
        const SizedBox(height: 14),

        // 3. Support Pitch & Actions
        Text(
          l10n.settingsDevSupportPitch,
          style: TextStyle(
            fontSize: 12.5,
            color: colors.textSecondary,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 14),

        // Primary CTA + matched-height Copy icon button
        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 46,
                child: ElevatedButton(
                  onPressed: () => launchBuyMeACoffeeUrl(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.coffee_rounded, size: 18),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          l10n.settingsDevBuyMeACoffee,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(
                        Icons.open_in_new_rounded,
                        size: 15,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Tooltip(
              message: _justCopied
                  ? l10n.settingsDevCopiedBtn
                  : l10n.settingsDevCopyLinkBtn,
              child: Material(
                color: colors.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(
                    color: _justCopied ? successAdaptive : colors.border,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: _handleCopyLink,
                  child: SizedBox(
                    width: 46,
                    height: 46,
                    child: Icon(
                      _justCopied
                          ? Icons.check_rounded
                          : Icons.content_copy_rounded,
                      size: 18,
                      color: _justCopied
                          ? successAdaptive
                          : colors.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 8),

        // Subtle centered external-link hint
        SizedBox(
          width: double.infinity,
          child: Text(
            l10n.settingsDevExternalHint,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              color: colors.textMuted,
              height: 1.35,
            ),
          ),
        ),
      ],
    );

    if (widget.embeddedInSheet) {
      return content;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.border),
      ),
      child: content,
    );
  }
}

/// Subtle, non-intrusive support banner for [ProfileScreen].
/// Tapping the banner opens [showSupportDeveloperSheet] so users can read
/// David's story and either open Buy Me a Coffee or copy the link.
class SupportDeveloperBanner extends StatelessWidget {
  const SupportDeveloperBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final primaryAdaptive = AppColors.primaryAdaptive(colors.isDark);

    return Material(
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => showSupportDeveloperSheet(context),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: colors.border),
                ),
                clipBehavior: Clip.antiAlias,
                child: Image.asset(
                  DeveloperSupportInfo.avatarAsset,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.profileSupportBannerTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: colors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.profileSupportBannerSub,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: colors.textSecondary,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: colors.isDark
                      ? AppColors.primary.withValues(alpha: 0.24)
                      : AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.coffee_rounded,
                      size: 15,
                      color: primaryAdaptive,
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 16,
                      color: primaryAdaptive,
                    ),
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

/// Modal bottom sheet displaying the full developer profile and support options.
Future<void> showSupportDeveloperSheet(BuildContext context) {
  final colors = context.colors;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: colors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetCtx) {
      final sheetColors = sheetCtx.colors;
      return SafeArea(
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
                    color: sheetColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      sheetCtx.l10n.profileSupportSheetTitle,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: sheetColors.textPrimary,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: sheetCtx.l10n.commonClose,
                    onPressed: () => Navigator.of(sheetCtx).pop(),
                    icon: Icon(
                      Icons.close_rounded,
                      color: sheetColors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              const SupportDeveloperCard(embeddedInSheet: true),
            ],
          ),
        ),
      );
    },
  );
}
