import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_color_theme.dart';
import '../../../core/providers.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/utils/time_utils.dart';
import '../../../shared/widgets/app_chip.dart';
import '../../../shared/widgets/app_segmented_control.dart';
import '../../../shared/widgets/subject_status.dart';
import '../domain/subject_model.dart';
import 'widgets/term_closure_stats_view.dart';

enum SubjectClosureDecision {
  continues,  // Continúa el próximo ciclo
  passed,     // Aprobada
  archived,   // No continúa / Se archiva
}

class CourseClosureScreen extends ConsumerStatefulWidget {
  final bool onlyExpired;

  const CourseClosureScreen({
    super.key,
    this.onlyExpired = false,
  });

  @override
  ConsumerState<CourseClosureScreen> createState() => _CourseClosureScreenState();
}

class _CourseClosureScreenState extends ConsumerState<CourseClosureScreen> {
  AppColorTheme get colors => context.colors;
  // Decisiones por asignatura: { subjectId: SubjectClosureDecision }
  final Map<String, SubjectClosureDecision> _decisions = {};
  // Fechas de prórroga para las que continúan: { subjectId: DateTime }
  final Map<String, DateTime> _nextStartDates = {};
  final Map<String, DateTime> _nextEndDates = {};
  final TermClosureStatsController _statsController =
      TermClosureStatsController();
  final PageController _pageController = PageController();
  bool _initialized = false;
  int _activeTab = 0; // 0: Subjects classification, 1: Term stats

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _selectTab(int tab) {
    if (_activeTab != tab) {
      setState(() => _activeTab = tab);
    }
    if (_pageController.hasClients && _pageController.page?.round() != tab) {
      _pageController.animateToPage(
        tab,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
      );
    }
  }

  DateTime _addYearsClamped(DateTime date, int years) {
    final targetYear = date.year + years;
    final maxDay = DateTime(targetYear, date.month + 1, 0).day;
    return DateTime(
      targetYear,
      date.month,
      date.day.clamp(1, maxDay),
    );
  }

  ({DateTime start, DateTime end}) _basePeriodForSubject(SubjectModel subject) {
    if (subject.startDate != null && subject.endDate != null) {
      return (
        start: DateTime(
          subject.startDate!.year,
          subject.startDate!.month,
          subject.startDate!.day,
        ),
        end: DateTime(
          subject.endDate!.year,
          subject.endDate!.month,
          subject.endDate!.day,
        ),
      );
    }
    final fallback = TimeUtils.calculateNextSubjectCycleDates(
      isAnnual: subject.isAnnual,
      previousStartDate: subject.startDate,
      previousEndDate: subject.endDate,
    );
    return (
      start: _addYearsClamped(fallback.nextStartDate, -1),
      end: _addYearsClamped(fallback.nextEndDate, -1),
    );
  }

  ({DateTime start, DateTime end}) _shiftedPeriodForSubject(
    SubjectModel subject,
    int yearOffset,
  ) {
    final base = _basePeriodForSubject(subject);
    return (
      start: _addYearsClamped(base.start, yearOffset),
      end: _addYearsClamped(base.end, yearOffset),
    );
  }

  int? _matchedYearOffset(
    SubjectModel subject,
    DateTime currentStart,
    DateTime currentEnd,
  ) {
    for (int offset = -2; offset <= 10; offset++) {
      final candidate = _shiftedPeriodForSubject(subject, offset);
      if (TimeUtils.calendarDaysBetween(candidate.start, currentStart) == 0 &&
          TimeUtils.calendarDaysBetween(candidate.end, currentEnd) == 0) {
        return offset;
      }
    }
    return null;
  }

  void _stepSubjectYear(
    SubjectModel subject,
    DateTime currentStart,
    DateTime currentEnd,
    int delta,
  ) {
    final matched = _matchedYearOffset(subject, currentStart, currentEnd);
    final int targetOffset;
    if (matched != null) {
      targetOffset = (matched + delta).clamp(-2, 10);
    } else {
      final base = _basePeriodForSubject(subject);
      final approxOffset = (currentStart.year - base.start.year).clamp(-2, 10);
      targetOffset = (approxOffset + delta).clamp(-2, 10);
    }
    final next = _shiftedPeriodForSubject(subject, targetOffset);
    setState(() {
      _nextStartDates[subject.id] = next.start;
      _nextEndDates[subject.id] = next.end;
    });
  }

  void _initDecisions(List<SubjectModel> targetSubjects) {
    if (_initialized) return;
    for (final s in targetSubjects) {
      // Por defecto para expiradas: sugiere aprobada o continuar
      _decisions[s.id] = SubjectClosureDecision.passed;
      final next = _shiftedPeriodForSubject(s, 1);
      _nextStartDates[s.id] = next.start;
      _nextEndDates[s.id] = next.end;
    }
    _initialized = true;
  }

  Future<void> _selectNewDates(BuildContext context, SubjectModel subject) async {
    final currentStart = _nextStartDates[subject.id] ?? DateTime.now();
    final currentEnd = _nextEndDates[subject.id] ?? DateTime.now().add(const Duration(days: 120));

    final initialStart = currentStart.isBefore(DateTime.now()) ? DateTime.now() : currentStart;
    final initialEnd = currentEnd.isAfter(initialStart) ? currentEnd : initialStart.add(const Duration(days: 120));

    final isDark = colors.isDark;

    final pickedRange = await showDateRangePicker(
      context: context,
      initialDateRange: DateTimeRange(start: initialStart, end: initialEnd),
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
      locale: Localizations.localeOf(context),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            scaffoldBackgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
            appBarTheme: AppBarTheme(
              backgroundColor: isDark ? const Color(0xFF1E293B) : AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 0,
            ),
            datePickerTheme: DatePickerThemeData(
              backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
              headerBackgroundColor: isDark ? const Color(0xFF1E293B) : AppColors.primary,
              headerForegroundColor: Colors.white,
              surfaceTintColor: Colors.transparent,
              rangePickerHeaderBackgroundColor: isDark ? const Color(0xFF1E293B) : AppColors.primary,
              rangePickerHeaderForegroundColor: Colors.white,
              rangeSelectionBackgroundColor: isDark
                  ? AppColors.primary.withValues(alpha: 0.22)
                  : AppColors.primary.withValues(alpha: 0.15),
              rangeSelectionOverlayColor: WidgetStateProperty.all(
                AppColors.primary.withValues(alpha: 0.1),
              ),
              todayBackgroundColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return AppColors.primary;
                }
                return Colors.transparent;
              }),
              todayForegroundColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return Colors.white;
                }
                return AppColors.primary;
              }),
              dayBackgroundColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return AppColors.primary;
                }
                return null;
              }),
              dayForegroundColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return Colors.white;
                }
                return isDark ? const Color(0xFFF8FAFC) : const Color(0xFF1E2638);
              }),
            ),
            colorScheme: isDark
                ? ColorScheme.dark(
                    primary: AppColors.primary,
                    onPrimary: Colors.white,
                    secondary: AppColors.primary,
                    surface: const Color(0xFF1E293B),
                    onSurface: const Color(0xFFF8FAFC),
                    primaryContainer: AppColors.primary.withValues(alpha: 0.25),
                    onPrimaryContainer: Colors.white,
                    secondaryContainer: AppColors.primary.withValues(alpha: 0.2),
                    onSecondaryContainer: Colors.white,
                  )
                : ColorScheme.light(
                    primary: AppColors.primary,
                    onPrimary: Colors.white,
                    secondary: AppColors.primary,
                    surface: Colors.white,
                    onSurface: const Color(0xFF1E2638),
                    primaryContainer: AppColors.primary.withValues(alpha: 0.15),
                    onPrimaryContainer: AppColors.primary,
                  ),
          ),
          child: child!,
        );
      },
    );
    if (pickedRange != null) {
      setState(() {
        _nextStartDates[subject.id] = pickedRange.start;
        _nextEndDates[subject.id] = pickedRange.end;
      });
    }
  }

  Future<void> _applyClosure(List<SubjectModel> subjects) async {
    final updatedList = <SubjectModel>[];
    int passedCount = 0;
    int continuesCount = 0;
    int archivedCount = 0;

    for (final s in subjects) {
      final decision = _decisions[s.id];
      if (decision == null) continue;

      switch (decision) {
        case SubjectClosureDecision.continues:
          final nextDates = TimeUtils.calculateNextSubjectCycleDates(
            isAnnual: s.isAnnual,
            previousStartDate: s.startDate,
            previousEndDate: s.endDate,
          );
          final nextStart = _nextStartDates[s.id] ?? nextDates.nextStartDate;
          final nextEnd = _nextEndDates[s.id] ?? nextDates.nextEndDate;
          updatedList.add(s.copyWith(
            startDate: nextStart,
            endDate: nextEnd,
            isPassed: false,
            isArchived: false,
          ));
          continuesCount++;
          break;

        case SubjectClosureDecision.passed:
          updatedList.add(s.copyWith(
            isPassed: true,
            isArchived: false,
          ));
          passedCount++;
          break;

        case SubjectClosureDecision.archived:
          updatedList.add(s.copyWith(
            isPassed: false,
            isArchived: true,
          ));
          archivedCount++;
          break;
      }
    }

    if (updatedList.isNotEmpty) {
      await ref.read(subjectsProvider.notifier).updateSubjects(updatedList);
    }

    if (!mounted) return;
    final l10n = context.l10n;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          l10n.closureAppliedSnackbar(
            passedCount,
            continuesCount,
            archivedCount,
          ),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF0F766E),
        behavior: SnackBarBehavior.floating,
      ),
    );

    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/pomodoro');
    }
  }

  @override
  Widget build(BuildContext context) {
    final allSubjects = ref.watch(subjectsProvider);
    final now = DateTime.now();

    // Filtrar asignaturas objetivo
    final List<SubjectModel> targetSubjects;
    if (widget.onlyExpired) {
      targetSubjects = allSubjects.where((s) {
        if (s.isArchived || s.isPassed) return false;
        return s.isExpired;
      }).toList();
    } else {
      // Manual desde ajustes: todas las materias activas
      targetSubjects = allSubjects.where((s) => !s.isArchived && !s.isPassed).toList();
    }

    targetSubjects.sort((a, b) {
      if (a.isExpired != b.isExpired) {
        return a.isExpired ? -1 : 1;
      }
      final aEnd = a.endDate;
      final bEnd = b.endDate;
      if (aEnd == null && bEnd == null) {
        return a.name.toLowerCase().compareTo(b.name.toLowerCase());
      }
      if (aEnd == null) return 1;
      if (bEnd == null) return -1;
      // Expired: most recently ended first (descending).
      // Active/upcoming: ending soonest first (ascending).
      final cmp = a.isExpired ? bEnd.compareTo(aEnd) : aEnd.compareTo(bEnd);
      return cmp != 0
          ? cmp
          : a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });

    _initDecisions(targetSubjects);

    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        leading: widget.onlyExpired
            ? null
            : IconButton(
                tooltip: l10n.commonBack,
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: () =>
                    context.canPop() ? context.pop() : context.go('/pomodoro'),
              ),
        title: Text(
          widget.onlyExpired
              ? l10n.closureExpiredTitle
              : l10n.closureManualTitle,
        ),
        actions: [
          if (targetSubjects.isNotEmpty && _activeTab == 1)
            IconButton(
              tooltip: l10n.closureShareStatsBtn,
              icon: const Icon(Icons.share_rounded),
              onPressed: _statsController.shareImage,
            ),
          if (widget.onlyExpired)
            TextButton(
              onPressed: () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go('/pomodoro');
                }
              },
              child: Text(l10n.commonLater),
            ),
        ],
      ),
      body: targetSubjects.isEmpty
          ? _buildEmptyState(context)
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
                  child: AppSegmentedControl<int>(
                    selected: _activeTab,
                    onChanged: _selectTab,
                    segments: [
                      AppSegment<int>(
                        value: 0,
                        label: l10n.closureTabSubjects,
                        icon: Icons.fact_check_outlined,
                        badge: '${targetSubjects.length}',
                      ),
                      AppSegment<int>(
                        value: 1,
                        label: l10n.closureTabStats,
                        icon: Icons.insights_rounded,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: PageView(
                    controller: _pageController,
                    onPageChanged: (index) {
                      if (_activeTab != index) {
                        setState(() => _activeTab = index);
                      }
                    },
                    children: [
                      Column(
                        children: [
                          _buildHeaderBanner(targetSubjects.length),
                          Expanded(
                            child: ListView.separated(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              itemCount: targetSubjects.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 12),
                              itemBuilder: (context, index) {
                                final subject = targetSubjects[index];
                                return _buildSubjectClosureCard(
                                  context,
                                  subject,
                                  now,
                                );
                              },
                            ),
                          ),
                          _buildBottomActionBar(targetSubjects),
                        ],
                      ),
                      TermClosureStatsView(
                        targetSubjects: targetSubjects,
                        decisions: _decisions,
                        onlyExpired: widget.onlyExpired,
                        controller: _statsController,
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildHeaderBanner(int count) {
    final isDark = colors.isDark;

    final Color bannerBg;
    final Color bannerBorder;
    final Color iconColor;
    final Color titleColor;
    final Color subtitleColor;

    if (widget.onlyExpired) {
      bannerBg = isDark ? const Color(0xFF78350F).withValues(alpha: 0.25) : const Color(0xFFFFFBEB);
      bannerBorder = isDark ? const Color(0xFFD97706).withValues(alpha: 0.45) : const Color(0xFFFDE68A);
      iconColor = isDark ? const Color(0xFFFBBF24) : const Color(0xFFD97706);
      titleColor = isDark ? const Color(0xFFFDE68A) : const Color(0xFF92400E);
      subtitleColor = isDark ? const Color(0xFFFCD34D).withValues(alpha: 0.85) : const Color(0xFFB45309);
    } else {
      bannerBg = isDark
          ? AppColors.info.withValues(alpha: 0.16)
          : AppColors.infoLight;
      bannerBorder = isDark
          ? AppColors.infoOnDark.withValues(alpha: 0.35)
          : const Color(0xFFBFDBFE);
      iconColor = AppColors.infoAdaptive(isDark);
      titleColor = colors.textPrimary;
      subtitleColor = colors.textSecondary;
    }

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bannerBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: bannerBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            widget.onlyExpired ? Icons.schedule_rounded : Icons.school_rounded,
            color: iconColor,
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.onlyExpired
                      ? context.l10n.closureExpiredBannerTitle(count)
                      : context.l10n.closureManualBannerTitle(count),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: titleColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.onlyExpired
                      ? context.l10n.closureExpiredBannerSub
                      : context.l10n.closureManualBannerSub,
                  style: TextStyle(
                    fontSize: 12,
                    color: subtitleColor,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubjectClosureCard(BuildContext context, SubjectModel subject, DateTime now) {
    final decision = _decisions[subject.id] ?? SubjectClosureDecision.passed;
    final fallbackDates = TimeUtils.calculateNextSubjectCycleDates(
      isAnnual: subject.isAnnual,
      previousStartDate: subject.startDate,
      previousEndDate: subject.endDate,
    );
    final nextStartDate = _nextStartDates[subject.id] ?? fallbackDates.nextStartDate;
    final nextEndDate = _nextEndDates[subject.id] ?? fallbackDates.nextEndDate;

    final isExpired = subject.isExpired;
    final isDark = colors.isDark;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: colors.border,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Cabecera: Icono, Nombre, Modalidad, Estado de fecha
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: subject.displayColor(colors.isDark).withValues(alpha: colors.isDark ? 0.25 : 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(subject.iconData, color: subject.displayColor(colors.isDark), size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      subject.name,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: colors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        AppChip(
                          label: subject.isAnnual
                              ? context.l10n.studiesModalityAnnual
                              : context.l10n.studiesModalitySemester,
                          variant: AppChipVariant.neutral,
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          borderRadius: BorderRadius.circular(6),
                          textStyle: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (subject.endDate != null)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                isExpired ? Icons.warning_amber_rounded : Icons.event_rounded,
                                size: 13,
                                color: isExpired
                                    ? AppColors.warningAdaptive(isDark)
                                    : colors.textSecondary,
                              ),
                              const SizedBox(width: 3),
                              Flexible(
                                child: Text(
                                  isExpired
                                      ? context.l10n.closureEndedLabel(
                                          DateFormat(
                                            'd MMM yyyy',
                                            context.l10n.localeName,
                                          ).format(subject.endDate!),
                                        )
                                      : context.l10n.subjectDetailEndsOn(
                                          DateFormat(
                                            'd MMM yyyy',
                                            context.l10n.localeName,
                                          ).format(subject.endDate!),
                                        ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: isExpired ? FontWeight.bold : FontWeight.normal,
                                    color: isExpired
                                        ? AppColors.warningAdaptive(isDark)
                                        : colors.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Selector de Decisión: [ 🎓 Aprobada ] [ 🟢 Sigue ] [ ⚪ Archivar ]
          Row(
            children: [
              _buildDecisionButton(
                title: context.l10n.closureDecisionPassed,
                icon: SubjectStatus.passed.icon,
                selected: decision == SubjectClosureDecision.passed,
                activeColor: AppColors.success,
                onTap: () {
                  setState(
                    () => _decisions[subject.id] = SubjectClosureDecision.passed,
                  );
                },
              ),
              const SizedBox(width: 8),
              _buildDecisionButton(
                title: context.l10n.closureDecisionContinues,
                icon: Icons.autorenew_rounded,
                selected: decision == SubjectClosureDecision.continues,
                activeColor: AppColors.primary,
                onTap: () {
                  setState(
                    () =>
                        _decisions[subject.id] = SubjectClosureDecision.continues,
                  );
                },
              ),
              const SizedBox(width: 8),
              _buildDecisionButton(
                title: context.l10n.subjectDetailArchive,
                icon: SubjectStatus.inactive.icon,
                selected: decision == SubjectClosureDecision.archived,
                activeColor: colors.textSecondary,
                activeForegroundColor: isDark ? colors.background : Colors.white,
                onTap: () {
                  setState(
                    () =>
                        _decisions[subject.id] = SubjectClosureDecision.archived,
                  );
                },
              ),
            ],
          ),

          // Resultado: estado en el que quedará la asignatura con esta decisión
          const SizedBox(height: 12),
          _buildResultPreview(
            context,
            subject,
            decision,
            nextStartDate,
            nextEndDate,
          ),

          // Si está aprobada o archivada, mostrar aviso informativo
          if (decision == SubjectClosureDecision.passed) ...[
            const SizedBox(height: 12),
            _buildDecisionInfoBox(context.l10n.closurePassedInfo),
          ] else if (decision == SubjectClosureDecision.archived) ...[
            const SizedBox(height: 12),
            _buildDecisionInfoBox(context.l10n.closureArchiveInfo),
          ],

          // Si la decisión es que sigue, mostrar selector por año conservando fechas originales
          if (decision == SubjectClosureDecision.continues) ...[
            const SizedBox(height: 12),
            _buildYearlyPeriodSelector(
              context: context,
              subject: subject,
              currentStart: nextStartDate,
              currentEnd: nextEndDate,
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: colors.surfaceVariant,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: colors.border,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            const Icon(
                              Icons.calendar_today_rounded,
                              size: 14,
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                context.l10n.closureNextTermRange(
                                  DateFormat(
                                    'd MMM yyyy',
                                    context.l10n.localeName,
                                  ).format(nextStartDate),
                                  DateFormat(
                                    'd MMM yyyy',
                                    context.l10n.localeName,
                                  ).format(nextEndDate),
                                ),
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: colors.textPrimary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      InkWell(
                        onTap: () => _selectNewDates(context, subject),
                        borderRadius: BorderRadius.circular(6),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          child: Text(
                            context.l10n.commonChange,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.hourglass_empty_rounded,
                        size: 12,
                        color: colors.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          context.l10n.closureInactiveUntil(
                            TimeUtils.formatFullDate(
                              nextStartDate,
                              locale: context.l10n.localeName,
                            ),
                          ),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildResultPreview(
    BuildContext context,
    SubjectModel subject,
    SubjectClosureDecision decision,
    DateTime nextStart,
    DateTime nextEnd,
  ) {
    final l10n = context.l10n;
    final SubjectModel preview;
    switch (decision) {
      case SubjectClosureDecision.passed:
        preview = subject.copyWith(isPassed: true, isArchived: false);
      case SubjectClosureDecision.archived:
        preview = subject.copyWith(isArchived: true, isPassed: false);
      case SubjectClosureDecision.continues:
        preview = subject.copyWith(
          isPassed: false,
          isArchived: false,
          startDate: nextStart,
          endDate: nextEnd,
        );
    }
    final currentStatus = subject.status;
    final resultStatus = preview.status;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: colors.surfaceVariant,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.border),
      ),
      child: Wrap(
        spacing: 8,
        runSpacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            l10n.closureResultLabel,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: colors.textSecondary,
            ),
          ),
          AppChip(
            label: currentStatus.label(l10n, subject),
            icon: currentStatus.icon,
            variant: currentStatus.chipVariant,
            iconSize: 12,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            borderRadius: BorderRadius.circular(8),
            textStyle: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
          Icon(
            Icons.arrow_forward_rounded,
            size: 14,
            color: colors.textSecondary,
          ),
          AppChip(
            label: resultStatus.label(l10n, preview),
            icon: resultStatus.icon,
            variant: resultStatus.chipVariant,
            iconSize: 12,
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            borderRadius: BorderRadius.circular(9),
            textStyle: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDecisionInfoBox(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: colors.surfaceVariant,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline_rounded,
            size: 16,
            color: colors.textSecondary,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 12,
                color: colors.textSecondary,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildYearlyPeriodSelector({
    required BuildContext context,
    required SubjectModel subject,
    required DateTime currentStart,
    required DateTime currentEnd,
  }) {
    final l10n = context.l10n;
    final matched = _matchedYearOffset(subject, currentStart, currentEnd);
    final canStepBack = matched == null || matched > -2;
    final canStepForward = matched == null || matched < 10;
    final isCustom = matched == null;
    final label = isCustom
        ? l10n.createSubjectPeriodCustom
        : (currentStart.year == currentEnd.year
            ? '${currentStart.year}'
            : '${currentStart.year} – ${currentEnd.year}');

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: colors.surfaceVariant,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: l10n.createSubjectPeriodPrevTooltip,
            onPressed: canStepBack
                ? () => _stepSubjectYear(subject, currentStart, currentEnd, -1)
                : null,
            icon: Icon(
              Icons.chevron_left_rounded,
              color: canStepBack ? colors.textPrimary : colors.textMuted,
            ),
          ),
          Expanded(
            child: Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
                color: isCustom
                    ? AppColors.primaryAdaptive(colors.isDark)
                    : colors.textPrimary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          IconButton(
            tooltip: l10n.createSubjectPeriodNextTooltip,
            onPressed: canStepForward
                ? () => _stepSubjectYear(subject, currentStart, currentEnd, 1)
                : null,
            icon: Icon(
              Icons.chevron_right_rounded,
              color: canStepForward ? colors.textPrimary : colors.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDecisionButton({
    required String title,
    required IconData icon,
    required bool selected,
    required Color activeColor,
    required VoidCallback onTap,
    Color activeForegroundColor = Colors.white,
  }) {
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        label: title,
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
            decoration: BoxDecoration(
              color: selected ? activeColor : colors.surfaceVariant,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: selected ? activeColor : colors.border,
                width: selected ? 1.5 : 1,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 15,
                  color: selected ? activeForegroundColor : colors.textSecondary,
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color:
                          selected ? activeForegroundColor : colors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomActionBar(List<SubjectModel> subjects) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.border)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton.icon(
            onPressed: () => _applyClosure(subjects),
            icon: const Icon(Icons.check_circle_rounded, size: 20),
            label: Text(
              context.l10n.closureConfirmBtn(subjects.length),
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: colors.isDark ? const Color(0xFF064E3B).withValues(alpha: 0.35) : const Color(0xFFF0FDF4),
                shape: BoxShape.circle,
                border: Border.all(color: colors.isDark ? const Color(0xFF059669).withValues(alpha: 0.5) : const Color(0xFFBBF7D0)),
              ),
              child: const Icon(
                Icons.check_circle_outline_rounded,
                color: Color(0xFF16A34A),
                size: 38,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              widget.onlyExpired
                  ? context.l10n.homeAllCaughtUpTitle
                  : context.l10n.studiesNoActiveTitle,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              widget.onlyExpired
                  ? context.l10n.closureEmptyExpiredDesc
                  : context.l10n.closureEmptyManualDesc,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go('/pomodoro');
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(context.l10n.commonBack),
            ),
          ],
        ),
      ),
    );
  }
}
