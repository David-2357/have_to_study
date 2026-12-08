import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../core/theme/app_color_theme.dart';
import '../l10n/l10n.dart';

class MainNavigationScaffold extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const MainNavigationScaffold({
    super.key,
    required this.navigationShell,
  });

  void _handleDestinationSelected(BuildContext context, int index) {
    HapticFeedback.selectionClick();
    if (index == navigationShell.currentIndex) {
      final rootNav = Navigator.maybeOf(context, rootNavigator: true);
      while (rootNav != null && rootNav.canPop()) {
        rootNav.pop();
      }
      final localNav = Navigator.maybeOf(context);
      while (localNav != null && localNav.canPop()) {
        localNav.pop();
      }
    }

    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final isDark = colors.isDark;
    final isExpandedWidth = MediaQuery.sizeOf(context).width >= 640;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
        systemStatusBarContrastEnforced: false,
        systemNavigationBarColor: isExpandedWidth ? colors.background : colors.surface,
        systemNavigationBarDividerColor: Colors.transparent,
        systemNavigationBarIconBrightness:
            isDark ? Brightness.light : Brightness.dark,
        systemNavigationBarContrastEnforced: false,
      ),
      child: isExpandedWidth
          ? Scaffold(
              backgroundColor: colors.background,
              body: Row(
                children: [
                  SafeArea(
                    right: false,
                    child: Container(
                      decoration: BoxDecoration(
                        color: colors.surface,
                        border: Border(
                          right: BorderSide(color: colors.border, width: 1),
                        ),
                      ),
                      child: NavigationRail(
                        selectedIndex: navigationShell.currentIndex,
                        onDestinationSelected: (i) =>
                            _handleDestinationSelected(context, i),
                        labelType: NavigationRailLabelType.all,
                        groupAlignment: -0.85,
                        destinations: [
                          NavigationRailDestination(
                            icon: const Icon(Icons.timer_outlined),
                            selectedIcon: const Icon(Icons.timer_rounded),
                            label: Text(l10n.navPomodoro),
                          ),
                          NavigationRailDestination(
                            icon: const Icon(Icons.menu_book_outlined),
                            selectedIcon: const Icon(Icons.menu_book_rounded),
                            label: Text(l10n.navStudies),
                          ),
                          NavigationRailDestination(
                            icon: const Icon(Icons.calendar_today_outlined),
                            selectedIcon: const Icon(Icons.calendar_month_rounded),
                            label: Text(l10n.navCalendar),
                          ),
                          NavigationRailDestination(
                            icon: const Icon(Icons.insert_chart_outlined_rounded),
                            selectedIcon: const Icon(Icons.bar_chart_rounded),
                            label: Text(l10n.navStatistics),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(child: navigationShell),
                ],
              ),
            )
          : Scaffold(
              backgroundColor: colors.background,
              body: navigationShell,
              bottomNavigationBar: Container(
                decoration: BoxDecoration(
                  color: colors.surface,
                  border: Border(
                    top: BorderSide(color: colors.border, width: 1),
                  ),
                ),
                child: NavigationBar(
                  selectedIndex: navigationShell.currentIndex,
                  onDestinationSelected: (i) =>
                      _handleDestinationSelected(context, i),
                  destinations: [
                    NavigationDestination(
                      icon: const Icon(Icons.timer_outlined),
                      selectedIcon: const Icon(Icons.timer_rounded),
                      label: l10n.navPomodoro,
                    ),
                    NavigationDestination(
                      icon: const Icon(Icons.menu_book_outlined),
                      selectedIcon: const Icon(Icons.menu_book_rounded),
                      label: l10n.navStudies,
                    ),
                    NavigationDestination(
                      icon: const Icon(Icons.calendar_today_outlined),
                      selectedIcon: const Icon(Icons.calendar_month_rounded),
                      label: l10n.navCalendar,
                    ),
                    NavigationDestination(
                      icon: const Icon(Icons.insert_chart_outlined_rounded),
                      selectedIcon: const Icon(Icons.bar_chart_rounded),
                      label: l10n.navStatistics,
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
