import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_color_theme.dart';
import '../../core/providers.dart';
import '../../l10n/l10n.dart';
import 'student_avatar.dart';

class AppHeader extends ConsumerWidget {
  final String subtitle;
  final Widget? trailing;
  final Widget? leadingAction;

  const AppHeader({
    super.key,
    required this.subtitle,
    this.trailing,
    this.leadingAction,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final colors = context.colors;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 16, 10),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: colors.border, width: 1),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(9),
              child: Image.asset(
                'assets/icon/app_icon.png',
                width: 38,
                height: 38,
                fit: BoxFit.cover,
                filterQuality: FilterQuality.medium,
                errorBuilder: (_, _, _) => Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: const Icon(
                    Icons.school_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  context.l10n.appTitleLower,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: colors.textPrimary,
                    letterSpacing: -0.3,
                  ),
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (trailing != null)
            trailing!
          else
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ?leadingAction,
                IconButton(
                  tooltip: context.l10n.commonSettings,
                  icon: Icon(Icons.settings_outlined, color: colors.textPrimary),
                  onPressed: () => context.push('/settings'),
                ),
                Semantics(
                  button: true,
                  label: context.l10n.avatarSemanticOpen(profile.displayName),
                  child: Tooltip(
                    message: context.l10n.profileTitle,
                    child: InkResponse(
                      onTap: () => context.push('/profile'),
                      radius: 24,
                      child: Padding(
                        padding: const EdgeInsets.all(6),
                        child: StudentAvatar(
                          profile: profile,
                          size: 36,
                          borderRadius: 18,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
