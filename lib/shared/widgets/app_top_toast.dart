import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_color_theme.dart';
import '../../core/theme/app_colors.dart';

/// Displays a sleek, non-intrusive top toast banner anchored below the status
/// bar that slides in smoothly, auto-dismisses after [duration], and can be
/// dismissed early by tapping or swiping upward.
class AppTopToast {
  AppTopToast._();

  static OverlayEntry? _activeEntry;

  static void showOnNavigator(
    GlobalKey<NavigatorState> navigatorKey, {
    required String title,
    String? subtitle,
    IconData icon = Icons.verified_user_rounded,
    Color? accentColor,
    Duration duration = const Duration(seconds: 4),
  }) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final overlay = navigatorKey.currentState?.overlay;
      if (overlay == null || !overlay.mounted) return;
      show(
        overlay,
        title: title,
        subtitle: subtitle,
        icon: icon,
        accentColor: accentColor,
        duration: duration,
      );
    });
  }

  static void show(
    OverlayState overlay, {
    required String title,
    String? subtitle,
    IconData icon = Icons.verified_user_rounded,
    Color? accentColor,
    Duration duration = const Duration(seconds: 4),
  }) {
    dismiss();
    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _TopToastOverlay(
        title: title,
        subtitle: subtitle,
        icon: icon,
        accentColor: accentColor,
        duration: duration,
        onDismissed: () {
          if (_activeEntry == entry) {
            _activeEntry = null;
          }
          if (entry.mounted) {
            entry.remove();
          }
        },
      ),
    );
    _activeEntry = entry;
    overlay.insert(entry);
  }

  static void dismiss() {
    final current = _activeEntry;
    _activeEntry = null;
    if (current != null && current.mounted) {
      current.remove();
    }
  }
}

class _TopToastOverlay extends StatefulWidget {
  final String title;
  final String? subtitle;
  final IconData icon;
  final Color? accentColor;
  final Duration duration;
  final VoidCallback onDismissed;

  const _TopToastOverlay({
    required this.title,
    this.subtitle,
    required this.icon,
    this.accentColor,
    required this.duration,
    required this.onDismissed,
  });

  @override
  State<_TopToastOverlay> createState() => _TopToastOverlayState();
}

class _TopToastOverlayState extends State<_TopToastOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _slideAnimation;
  late final Animation<double> _fadeAnimation;
  Timer? _autoDismissTimer;
  bool _isDismissing = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
      reverseDuration: const Duration(milliseconds: 200),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, -1.15),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      ),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
      reverseCurve: Curves.easeIn,
    );

    _controller.forward();
    _autoDismissTimer = Timer(widget.duration, _dismiss);
  }

  Future<void> _dismiss() async {
    if (_isDismissing || !mounted) return;
    _isDismissing = true;
    _autoDismissTimer?.cancel();
    try {
      await _controller.reverse();
    } finally {
      if (mounted) {
        widget.onDismissed();
      }
    }
  }

  @override
  void dispose() {
    _autoDismissTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final accent =
        widget.accentColor ?? AppColors.tealAdaptive(colors.isDark);
    final iconBg = colors.isDark
        ? accent.withValues(alpha: 0.20)
        : accent.withValues(alpha: 0.12);

    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: SlideTransition(
                position: _slideAnimation,
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: GestureDetector(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      _dismiss();
                    },
                    onVerticalDragEnd: (details) {
                      if ((details.primaryVelocity ?? 0) < -120) {
                        _dismiss();
                      }
                    },
                    child: Material(
                      color: colors.surface,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(
                          color: accent.withValues(
                            alpha: colors.isDark ? 0.42 : 0.32,
                          ),
                        ),
                      ),
                      shadowColor: Colors.black.withValues(
                        alpha: colors.isDark ? 0.45 : 0.14,
                      ),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(
                                alpha: colors.isDark ? 0.32 : 0.10,
                              ),
                              blurRadius: 18,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: iconBg,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  widget.icon,
                                  color: accent,
                                  size: 19,
                                ),
                              ),
                              const SizedBox(width: 11),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      widget.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w800,
                                        color: colors.textPrimary,
                                      ),
                                    ),
                                    if (widget.subtitle != null &&
                                        widget.subtitle!.isNotEmpty) ...[
                                      const SizedBox(height: 2),
                                      Text(
                                        widget.subtitle!,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w500,
                                          color: colors.textSecondary,
                                          height: 1.3,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
