import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_color_theme.dart';
import 'app_chip.dart';

/// Centralized statistics / metric card component used across Have to Study.
class StatCard extends StatelessWidget {
  final String title;
  final String value;
  final Widget? valueWidget;
  final IconData icon;
  final Color iconColor;
  final Color? iconBg;
  final bool showIconContainer;
  final String? subtitle;
  final Widget? subtitleWidget;
  final Color? subtitleColor;
  final IconData? subtitleIcon;
  final bool hasBadge;
  final AppChipVariant badgeVariant;
  final double? progress;
  final Color? progressColor;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final double valueFontSize;
  final double? height;
  final bool isExpanded;
  final VoidCallback? onTap;

  const StatCard({
    super.key,
    required this.title,
    this.value = '',
    this.valueWidget,
    required this.icon,
    required this.iconColor,
    this.iconBg,
    this.showIconContainer = true,
    this.subtitle,
    this.subtitleWidget,
    this.subtitleColor,
    this.subtitleIcon,
    this.hasBadge = false,
    this.badgeVariant = AppChipVariant.info,
    this.progress,
    this.progressColor,
    this.padding = const EdgeInsets.all(14),
    this.borderRadius = 16,
    this.valueFontSize = 22,
    this.height,
    this.isExpanded = false,
    this.onTap,
  });

  Color _resolveIconColor(bool isDark) {
    if (!isDark) return iconColor;
    if (iconColor == AppColors.primary || iconColor == const Color(0xFFC0392B)) {
      return AppColors.primaryOnDark;
    }
    if (iconColor == AppColors.teal || iconColor == const Color(0xFF16A085)) {
      return AppColors.tealOnDark;
    }
    if (iconColor == AppColors.info || iconColor == const Color(0xFF2980B9)) {
      return AppColors.infoOnDark;
    }
    if (iconColor == AppColors.indigo || iconColor == const Color(0xFF818CF8)) {
      return AppColors.indigoOnDark;
    }
    if (iconColor == const Color(0xFF9333EA) ||
        iconColor == const Color(0xFF8B5CF6) ||
        iconColor == AppColors.purple) {
      return AppColors.purpleOnDark;
    }
    if (iconColor == const Color(0xFFEA580C) || iconColor == AppColors.warning) {
      return AppColors.warningOnDark;
    }
    return iconColor;
  }

  Color _resolveIconBg(bool isDark, Color effectiveIconColor) {
    if (isDark) {
      return effectiveIconColor.withValues(alpha: 0.2);
    }
    if (iconBg != null) {
      return iconBg!;
    }
    if (iconColor == AppColors.primary) {
      return AppColors.primaryLight;
    }
    if (iconColor == AppColors.teal) {
      return AppColors.tealLight;
    }
    if (iconColor == AppColors.info) {
      return AppColors.infoLight;
    }
    return iconColor.withValues(alpha: 0.12);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = colors.isDark;

    final effectiveIconColor = _resolveIconColor(isDark);
    final effectiveIconBg = _resolveIconBg(isDark, effectiveIconColor);

    final cardChild = Container(
      height: height,
      padding: padding,
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: colors.textSecondary,
                        letterSpacing: 0.3,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (showIconContainer)
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: effectiveIconBg,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(icon, color: effectiveIconColor, size: 15),
                    )
                  else
                    Icon(icon, color: effectiveIconColor, size: 15),
                ],
              ),
              const SizedBox(height: 8),
              if (valueWidget != null)
                valueWidget!
              else
                Text(
                  value,
                  style: TextStyle(
                    fontSize: valueFontSize,
                    fontWeight: FontWeight.w900,
                    color: colors.textPrimary,
                    letterSpacing: -0.5,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
            ],
          ),
          if (progress != null ||
              subtitleWidget != null ||
              (subtitle != null && subtitle!.isNotEmpty)) ...[
            const SizedBox(height: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (progress != null) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                      value: progress!.clamp(0.0, 1.0),
                      backgroundColor: colors.surfaceVariant,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        progressColor ?? AppColors.primaryAdaptive(isDark),
                      ),
                      minHeight: 4,
                    ),
                  ),
                  if (subtitleWidget != null ||
                      (subtitle != null && subtitle!.isNotEmpty))
                    const SizedBox(height: 6),
                ],
                if (subtitleWidget != null)
                  subtitleWidget!
                else if (subtitle != null && subtitle!.isNotEmpty) ...[
                  if (hasBadge)
                    AppChip(
                      label: subtitle!,
                      variant: badgeVariant,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      borderRadius: BorderRadius.circular(6),
                      textStyle: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    )
                  else
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (subtitleIcon != null) ...[
                          Icon(
                            subtitleIcon,
                            size: 13,
                            color: subtitleColor ?? colors.textSecondary,
                          ),
                          const SizedBox(width: 4),
                        ],
                        Flexible(
                          child: Text(
                            subtitle!,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: subtitleColor ?? colors.textSecondary,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                ],
              ],
            ),
          ],
        ],
      ),
    );

    final finalWidget = onTap != null
        ? Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(borderRadius),
              child: cardChild,
            ),
          )
        : cardChild;

    return isExpanded ? Expanded(child: finalWidget) : finalWidget;
  }
}
