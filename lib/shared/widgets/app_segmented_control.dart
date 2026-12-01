import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme/app_color_theme.dart';
import '../../core/theme/app_colors.dart';

class AppSegment<T> {
  final T value;
  final String label;
  final IconData? icon;
  final String? badge;

  const AppSegment({
    required this.value,
    required this.label,
    this.icon,
    this.badge,
  });
}

/// Accessible, reduce-motion aware segmented control consistent across screens.
class AppSegmentedControl<T> extends StatelessWidget {
  final List<AppSegment<T>> segments;
  final T selected;
  final ValueChanged<T> onChanged;
  final bool expanded;

  const AppSegmentedControl({
    super.key,
    required this.segments,
    required this.selected,
    required this.onChanged,
    this.expanded = true,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final disableMotion = MediaQuery.disableAnimationsOf(context);
    final accent = AppColors.primaryAdaptive(colors.isDark);

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: colors.surfaceVariant,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.border.withValues(alpha: 0.7)),
      ),
      child: Row(
        mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
        children: [
          for (int i = 0; i < segments.length; i++) ...[
            if (i > 0) const SizedBox(width: 4),
            if (expanded)
              Expanded(child: _buildSegment(context, segments[i], colors, accent, disableMotion))
            else
              _buildSegment(context, segments[i], colors, accent, disableMotion),
          ],
        ],
      ),
    );
  }

  Widget _buildSegment(
    BuildContext context,
    AppSegment<T> segment,
    AppColorTheme colors,
    Color accent,
    bool disableMotion,
  ) {
    final isSelected = segment.value == selected;
    final isNarrow = MediaQuery.sizeOf(context).width < 360;

    return Semantics(
      button: true,
      selected: isSelected,
      label: segment.badge != null
          ? '${segment.label}, ${segment.badge}'
          : segment.label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            if (!isSelected) {
              HapticFeedback.selectionClick();
              onChanged(segment.value);
            }
          },
          borderRadius: BorderRadius.circular(10),
          child: AnimatedContainer(
            duration: disableMotion
                ? Duration.zero
                : const Duration(milliseconds: 180),
            curve: Curves.easeOutCubic,
            constraints: const BoxConstraints(minHeight: 40),
            padding: EdgeInsets.symmetric(
              horizontal: isNarrow ? 8 : 12,
              vertical: 8,
            ),
            decoration: BoxDecoration(
              color: isSelected ? colors.surface : Colors.transparent,
              borderRadius: BorderRadius.circular(10),
              border: isSelected
                  ? Border.all(color: colors.border.withValues(alpha: 0.9))
                  : null,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (segment.icon != null) ...[
                  Icon(
                    segment.icon,
                    size: 16,
                    color: isSelected ? accent : colors.textSecondary,
                  ),
                  const SizedBox(width: 6),
                ],
                Flexible(
                  child: Text(
                    segment.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                      color: isSelected ? colors.textPrimary : colors.textSecondary,
                    ),
                  ),
                ),
                if (segment.badge != null) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? (colors.isDark
                              ? AppColors.primary.withValues(alpha: 0.25)
                              : AppColors.primaryLight)
                          : colors.background.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      segment.badge!,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: isSelected ? accent : colors.textSecondary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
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
