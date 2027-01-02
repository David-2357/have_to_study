import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../app/router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_color_theme.dart';
import '../../../core/services/backup_service.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/providers.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/app_top_toast.dart';

class SplashScreen extends ConsumerStatefulWidget {
  final String? nextRoute;

  const SplashScreen({super.key, this.nextRoute});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _fadeAnimation;
  Timer? _timer;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );

    _scaleAnimation = Tween<double>(begin: 0.94, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutCubic,
      ),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOut,
      ),
    );

    _controller.forward();
    _timer = Timer(const Duration(milliseconds: 1400), _navigateToNext);
  }

  Future<void> _navigateToNext() async {
    if (!mounted) return;

    if (widget.nextRoute != null) {
      context.go(widget.nextRoute!);
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    final hasCompleted = prefs.getBool('has_completed_onboarding') ?? false;

    if (hasCompleted) {
      unawaited(NotificationService().requestPermissions());
      final db = ref.read(appDatabaseProvider);
      final toastTitle = context.l10n.autoBackupToastTitle;
      final toastSubtitle = context.l10n.autoBackupToastSubtitle;
      unawaited(() async {
        final created = await BackupService.checkAndPerformAutoBackupWithDb(db);
        if (!created) return;
        await Future<void>.delayed(const Duration(milliseconds: 350));
        AppTopToast.showOnNavigator(
          rootNavigatorKey,
          title: toastTitle,
          subtitle: toastSubtitle,
        );
      }());

      final subjects = ref.read(subjectsProvider);
      final hasExpiredSubjects =
          subjects.any((s) => !s.isArchived && !s.isPassed && s.isExpired);

      if (hasExpiredSubjects) {
        if (!mounted) return;
        context.go('/course-closure?onlyExpired=true');
        return;
      }
    }

    if (!mounted) return;
    context.go(hasCompleted ? '/pomodoro' : '/onboarding');
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final disableMotion = MediaQuery.disableAnimationsOf(context);

    final content = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Spacer(flex: 3),
            Container(
              width: 108,
              height: 108,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(26),
                border: Border.all(color: colors.border, width: 1.5),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Image.asset(
                  'assets/icon/app_icon.png',
                  fit: BoxFit.cover,
                  filterQuality: FilterQuality.medium,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: AppColors.primary,
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.timer_outlined,
                        size: 54,
                        color: Colors.white,
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              context.l10n.appTitleLower,
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.6,
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              context.l10n.splashTagline,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: colors.textSecondary,
                height: 1.35,
              ),
            ),
            const Spacer(flex: 3),
            SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                valueColor: AlwaysStoppedAnimation<Color>(
                  AppColors.primaryAdaptive(colors.isDark),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'v2.1.2',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: colors.textMuted,
              ),
            ),
            const Spacer(flex: 1),
          ],
        ),
      ),
    );

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: disableMotion
            ? content
            : AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  return FadeTransition(
                    opacity: _fadeAnimation,
                    child: Transform.scale(
                      scale: _scaleAnimation.value,
                      child: child,
                    ),
                  );
                },
                child: content,
              ),
      ),
    );
  }
}
