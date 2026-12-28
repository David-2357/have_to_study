import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_color_theme.dart';
import '../../../shared/utils/time_utils.dart';
import '../../../shared/widgets/app_header.dart';
import '../../../shared/widgets/app_chip.dart';
import '../../../shared/widgets/subject_status.dart';
import '../../../shared/widgets/app_empty_state.dart';
import '../../../shared/widgets/app_segmented_control.dart';
import '../../../shared/widgets/responsive_content.dart';
import '../../../core/providers.dart';
import '../../../l10n/l10n.dart';
import '../domain/subject_model.dart';
import '../../academic_events/domain/academic_event_model.dart';
import '../../academic_events/presentation/create_event_sheet.dart';
import '../../../shared/widgets/academic_event_card.dart';

class StudiesScreen extends ConsumerStatefulWidget {
  const StudiesScreen({super.key});

  @override
  ConsumerState<StudiesScreen> createState() => _StudiesScreenState();
}

class _StudiesScreenState extends ConsumerState<StudiesScreen> {
  AppColorTheme get colors => context.colors;
  int get _selectedTab => ref.watch(studiesActiveTabProvider);
  PageController? _pageController;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  int _subjectFilter = 0; // 0: Activas, 1: Con entregas, 2: Archivadas, 3: Próximas, 4: Finalizadas sin resolver
  int _eventFilter = 0; // 0: Todos, 1: Exámenes, 2: Entregas, 3: Deberes
  bool _isUpcomingExpanded = false;
  bool _isInactiveExpanded = false;
  bool _isCompletedExpanded = false;
  bool _isPendingResolutionExpanded = true;

  final Set<String> _expandedEvents = {};

  PageController get _controller => _pageController ??= PageController(
        initialPage: ref.read(studiesActiveTabProvider),
      );

  @override
  void dispose() {
    _pageController?.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _selectTab(int tab) {
    if (_selectedTab != tab) {
      ref.read(studiesActiveTabProvider.notifier).state = tab;
    }
    final ctrl = _controller;
    if (ctrl.hasClients && ctrl.page?.round() != tab) {
      ctrl.animateToPage(
        tab,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _clearFilters() {
    setState(() {
      _searchController.clear();
      _searchQuery = '';
      if (_selectedTab == 0) {
        _subjectFilter = 0;
      } else {
        _eventFilter = 0;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    ref.listen<int>(studiesActiveTabProvider, (_, nextTab) {
      final ctrl = _pageController;
      if (ctrl != null &&
          ctrl.hasClients &&
          ctrl.page?.round() != nextTab) {
        ctrl.animateToPage(
          nextTab,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
        );
      }
    });
    final subjects = ref.watch(subjectsProvider);
    final events = ref.watch(academicEventsProvider);
    final sessions = ref.watch(focusSessionsProvider);
    final settings = ref.watch(settingsProvider);

    final activeSubjects = subjects.where((s) => s.isActive).toList();
    final activeCount = activeSubjects.length;
    final activeSubjectIds = activeSubjects.map((s) => s.id).toSet();
    final activeEvents = events
        .where((e) => activeSubjectIds.contains(e.subjectId))
        .toList();
    final pendingEvents = activeEvents.where((e) => !e.isCompleted).toList();

    final showCreationFab = _selectedTab == 0
        ? (subjects.isNotEmpty &&
            !(_subjectFilter == 0 && activeCount == 0 && _searchQuery.isEmpty))
        : (activeCount > 0 &&
            !(pendingEvents.isEmpty &&
                _eventFilter == 0 &&
                _searchQuery.isEmpty));

    return Scaffold(
      backgroundColor: colors.background,
      floatingActionButton: showCreationFab
          ? FloatingActionButton.extended(
              heroTag: 'studies_create_fab',
              onPressed: () {
                if (_selectedTab == 0) {
                  context.push('/create-subject');
                } else {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    useSafeArea: true,
                    backgroundColor: Colors.transparent,
                    builder: (context) => const CreateEventSheet(),
                  );
                }
              },
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 2,
              highlightElevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              icon: const Icon(Icons.add_rounded, size: 20),
              label: Text(
                _selectedTab == 0
                    ? context.l10n.studiesNewSubject
                    : context.l10n.studiesNewActivity,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.1,
                ),
              ),
            )
          : null,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ResponsiveContent(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppHeader(
                    subtitle: _selectedTab == 0
                        ? context.l10n.studiesActiveSubjectsSubtitle(activeCount)
                        : context.l10n
                            .studiesPendingActivitiesSubtitle(pendingEvents.length),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final hideTabIcons = constraints.maxWidth < 310;
                        final l10n = context.l10n;
                        return AppSegmentedControl<int>(
                          selected: _selectedTab,
                          onChanged: _selectTab,
                          segments: [
                            AppSegment(
                              value: 0,
                              label: l10n.studiesTabSubjects,
                              icon:
                                  hideTabIcons ? null : Icons.menu_book_rounded,
                              badge: '$activeCount',
                            ),
                            AppSegment(
                              value: 1,
                              label: l10n.studiesTabActivities,
                              icon: hideTabIcons
                                  ? null
                                  : Icons.assignment_outlined,
                              badge: '${pendingEvents.length}',
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: TextField(
                      controller: _searchController,
                      onChanged: (val) => setState(() => _searchQuery = val),
                      decoration: InputDecoration(
                        hintText: _selectedTab == 0
                            ? context.l10n.studiesSearchSubjectsHint
                            : context.l10n.studiesSearchEventsHint,
                        prefixIcon: Icon(
                          Icons.search_rounded,
                          color: colors.textMuted,
                          size: 20,
                        ),
                        suffixIcon: _searchQuery.isNotEmpty
                            ? IconButton(
                                tooltip: context.l10n.studiesClearSearch,
                                icon: Icon(
                                  Icons.close_rounded,
                                  color: colors.textSecondary,
                                  size: 18,
                                ),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _searchQuery = '');
                                },
                              )
                            : null,
                        fillColor: colors.surface,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
            Expanded(
              child: PageView(
                controller: _controller,
                onPageChanged: (index) {
                  if (_selectedTab != index) {
                    ref.read(studiesActiveTabProvider.notifier).state = index;
                  }
                },
                children: [
                  SingleChildScrollView(
                    padding: EdgeInsets.only(bottom: showCreationFab ? 92 : 32),
                    child: ResponsiveContent(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSubjectFilterChips(subjects, activeEvents),
                          const SizedBox(height: 16),
                          _buildSubjectsList(
                            context,
                            subjects,
                            activeEvents,
                            sessions,
                            settings.weekStartDay,
                          ),
                        ],
                      ),
                    ),
                  ),
                  SingleChildScrollView(
                    padding: EdgeInsets.only(bottom: showCreationFab ? 92 : 32),
                    child: ResponsiveContent(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildEventFilterChips(activeEvents),
                          const SizedBox(height: 16),
                          _buildEventsList(
                            context,
                            activeEvents,
                            activeSubjects,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubjectFilterChips(
    List<SubjectModel> subjects,
    List<AcademicEventModel> events,
  ) {
    final active = subjects.where((s) => s.isActive).toList();
    final upcoming = subjects
        .where((s) => s.isUpcoming && !s.isArchived && !s.isPassed)
        .toList();
    final expiredPending = subjects
        .where((s) => s.isExpired && !s.isArchived && !s.isPassed)
        .toList();
    final archived = subjects.where((s) => s.isArchived).length;
    final passed = subjects.where((s) => s.isPassed).length;

    final l10n = context.l10n;
    final chips =
        <({String label, int index, IconData icon, Color iconColor})>[
      (
        label: l10n.studiesFilterActive(active.length),
        index: 0,
        icon: SubjectStatus.active.icon,
        iconColor: SubjectStatus.active.accent(colors),
      ),
      (
        label: l10n.studiesFilterAllSubjects(subjects.length),
        index: 6,
        icon: Icons.layers_outlined,
        iconColor: colors.textSecondary,
      ),
      if (upcoming.isNotEmpty)
        (
          label: l10n.studiesFilterUpcoming(upcoming.length),
          index: 3,
          icon: SubjectStatus.upcoming.icon,
          iconColor: SubjectStatus.upcoming.accent(colors),
        ),
      if (expiredPending.isNotEmpty)
        (
          label: l10n.studiesFilterExpired(expiredPending.length),
          index: 4,
          icon: SubjectStatus.ended.icon,
          iconColor: SubjectStatus.ended.accent(colors),
        ),
      (
        label: l10n.studiesFilterArchived(archived),
        index: 2,
        icon: SubjectStatus.inactive.icon,
        iconColor: SubjectStatus.inactive.accent(colors),
      ),
      if (passed > 0)
        (
          label: l10n.studiesFilterPassed(passed),
          index: 5,
          icon: SubjectStatus.passed.icon,
          iconColor: SubjectStatus.passed.accent(colors),
        ),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: chips.map((chip) {
          final isSelected = _subjectFilter == chip.index;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              avatar: Icon(
                chip.icon,
                size: 15,
                color: isSelected ? Colors.white : chip.iconColor,
              ),
              label: Text(chip.label),
              selected: isSelected,
              showCheckmark: false,
              selectedColor: AppColors.primary,
              backgroundColor: colors.surface,
              labelStyle: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                color: isSelected ? Colors.white : colors.textPrimary,
              ),
              side: BorderSide(
                color: isSelected ? AppColors.primary : colors.border,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              onSelected: (_) =>
                  setState(() => _subjectFilter = chip.index),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildEventFilterChips(List<AcademicEventModel> events) {
    final pending = events.where((e) => !e.isCompleted).toList();
    final exams = pending.where((e) => e.type == EventType.exam).length;
    final assignments =
        pending.where((e) => e.type == EventType.assignment).length;
    final activities =
        pending.where((e) => e.type == EventType.academicActivity).length;

    final l10n = context.l10n;
    final chips =
        <({String label, int index, IconData icon, Color iconColor})>[
      (
        label: l10n.studiesFilterAllEvents(pending.length),
        index: 0,
        icon: Icons.layers_outlined,
        iconColor: colors.textSecondary,
      ),
      (
        label: l10n.studiesFilterExams(exams),
        index: 1,
        icon: EventType.exam.iconData,
        iconColor: EventType.exam.displayForegroundColor(colors.isDark),
      ),
      (
        label: l10n.studiesFilterAssignments(assignments),
        index: 2,
        icon: EventType.assignment.iconData,
        iconColor: EventType.assignment.displayForegroundColor(colors.isDark),
      ),
      (
        label: l10n.studiesFilterHomework(activities),
        index: 3,
        icon: EventType.academicActivity.iconData,
        iconColor:
            EventType.academicActivity.displayForegroundColor(colors.isDark),
      ),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: chips.map((chip) {
          final isSelected = _eventFilter == chip.index;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              avatar: Icon(
                chip.icon,
                size: 15,
                color: isSelected ? Colors.white : chip.iconColor,
              ),
              label: Text(chip.label),
              selected: isSelected,
              showCheckmark: false,
              selectedColor: AppColors.primary,
              backgroundColor: colors.surface,
              labelStyle: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                color: isSelected ? Colors.white : colors.textPrimary,
              ),
              side: BorderSide(
                color: isSelected ? AppColors.primary : colors.border,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              onSelected: (_) => setState(() => _eventFilter = chip.index),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSubjectsList(
    BuildContext context,
    List<SubjectModel> subjects,
    List<AcademicEventModel> events,
    List<dynamic> sessions,
    String weekStartDay,
  ) {
    final l10n = context.l10n;
    if (subjects.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: AppEmptyState(
          icon: Icons.school_rounded,
          iconColor: AppColors.primary,
          title: l10n.studiesEmptyTitle,
          description: l10n.studiesEmptyDesc,
          actionLabel: l10n.studiesCreateFirstSubject,
          primaryAction: true,
          onAction: () => context.push('/create-subject'),
        ),
      );
    }

    final activeList = subjects.where((s) => s.isActive).toList();
    final upcomingList = subjects
        .where((s) => s.isUpcoming && !s.isArchived && !s.isPassed)
        .toList()
      ..sort(SubjectModel.compareUpcomingByStartDateAsc);
    final expiredPendingList = subjects
        .where((s) => s.isExpired && !s.isArchived && !s.isPassed)
        .toList();

    List<SubjectModel> filteredActive = activeList;
    List<SubjectModel> filteredUpcoming = upcomingList;
    List<SubjectModel> filteredExpiredPending = expiredPendingList;
    List<SubjectModel> singleFiltered = [];

    if (_subjectFilter == 2) {
      singleFiltered = subjects.where((s) => s.isArchived).toList();
    } else if (_subjectFilter == 3) {
      singleFiltered = upcomingList;
    } else if (_subjectFilter == 4) {
      singleFiltered = expiredPendingList;
    } else if (_subjectFilter == 5) {
      singleFiltered = subjects.where((s) => s.isPassed).toList();
    } else if (_subjectFilter == 6) {
      singleFiltered = List<SubjectModel>.from(subjects)
        ..sort((a, b) {
          final aStart = a.startDate;
          final bStart = b.startDate;
          if (aStart == null && bStart == null) {
            return a.name.toLowerCase().compareTo(b.name.toLowerCase());
          }
          if (aStart == null) return 1;
          if (bStart == null) return -1;
          final cmp = bStart.compareTo(aStart);
          return cmp != 0
              ? cmp
              : a.name.toLowerCase().compareTo(b.name.toLowerCase());
        });
    }

    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      filteredActive = filteredActive
          .where(
            (s) =>
                s.name.toLowerCase().contains(query) ||
                s.code.toLowerCase().contains(query),
          )
          .toList();
      filteredUpcoming = filteredUpcoming
          .where(
            (s) =>
                s.name.toLowerCase().contains(query) ||
                s.code.toLowerCase().contains(query),
          )
          .toList();
      filteredExpiredPending = filteredExpiredPending
          .where(
            (s) =>
                s.name.toLowerCase().contains(query) ||
                s.code.toLowerCase().contains(query),
          )
          .toList();
      singleFiltered = singleFiltered
          .where(
            (s) =>
                s.name.toLowerCase().contains(query) ||
                s.code.toLowerCase().contains(query),
          )
          .toList();
    }

    final hasContent = _subjectFilter == 0
        ? (filteredActive.isNotEmpty ||
            filteredUpcoming.isNotEmpty ||
            filteredExpiredPending.isNotEmpty)
        : singleFiltered.isNotEmpty;

    final startOfWeek =
        TimeUtils.startOfWeek(DateTime.now(), weekStartDay: weekStartDay);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_subjectFilter != 0 && singleFiltered.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: AppEmptyState(
              compact: true,
              icon: Icons.filter_list_off_rounded,
              iconColor: AppColors.indigo,
              title: l10n.studiesNoFilterResultsTitle,
              description: _searchQuery.isNotEmpty
                  ? l10n.studiesNoSearchMatchDesc(_searchQuery)
                  : l10n.studiesNoCategoryItemsDesc,
              actionLabel: l10n.studiesShowAllActive,
              actionIcon: Icons.refresh_rounded,
              onAction: _clearFilters,
            ),
          )
        else if (_subjectFilter == 0) ...[
          if (filteredActive.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: AppEmptyState(
                compact: hasContent,
                icon: _searchQuery.isNotEmpty
                    ? Icons.search_off_rounded
                    : Icons.school_outlined,
                iconColor: AppColors.primary,
                title: _searchQuery.isNotEmpty
                    ? l10n.studiesNoSearchActiveTitle
                    : l10n.studiesNoActiveTitle,
                description: _searchQuery.isNotEmpty
                    ? l10n.studiesNoSearchActiveDesc
                    : l10n.studiesNoActiveDesc,
                actionLabel: _searchQuery.isNotEmpty
                    ? l10n.studiesClearSearch
                    : l10n.selectActivityCreateSubject,
                actionIcon: _searchQuery.isNotEmpty
                    ? Icons.close_rounded
                    : Icons.add_rounded,
                primaryAction: _searchQuery.isEmpty,
                onAction: _searchQuery.isNotEmpty
                    ? _clearFilters
                    : () => context.push('/create-subject'),
              ),
            ),
          if (filteredActive.isNotEmpty)
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: filteredActive.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) => _buildSubjectCard(
                context,
                filteredActive[index],
                events,
                startOfWeek,
              ),
            ),
        ] else if (_subjectFilter == 6) ...[
          _buildAllSubjectsSections(
            context,
            singleFiltered,
            events,
            startOfWeek,
          ),
        ] else ...[
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: singleFiltered.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) => _buildSubjectCard(
              context,
              singleFiltered[index],
              events,
              startOfWeek,
            ),
          ),
        ],
        if (_subjectFilter == 0 && _searchQuery.isEmpty) ...[
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                if (filteredUpcoming.isNotEmpty) ...[
                  _buildCollapsibleSection(
                    title: l10n.studiesSectionUpcoming,
                    count: filteredUpcoming.length,
                    icon: SubjectStatus.upcoming.icon,
                    iconColor: SubjectStatus.upcoming.accent(colors),
                    isExpanded: _isUpcomingExpanded,
                    onToggle: () => setState(() {
                      _isUpcomingExpanded = !_isUpcomingExpanded;
                    }),
                    children: filteredUpcoming
                        .map(
                          (subject) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _buildSubjectCard(
                              context,
                              subject,
                              events,
                              startOfWeek,
                            ),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 10),
                ],
                if (filteredExpiredPending.isNotEmpty) ...[
                _buildCollapsibleSection(
                  title: l10n.studiesSectionExpired,
                  count: filteredExpiredPending.length,
                  icon: SubjectStatus.ended.icon,
                  iconColor: SubjectStatus.ended.accent(colors),
                  isExpanded: _isPendingResolutionExpanded,
                  onToggle: () => setState(() =>
                      _isPendingResolutionExpanded =
                          !_isPendingResolutionExpanded),
                  children: [
                    ...filteredExpiredPending.map((subject) {
                      final subColor = subject.displayColor(colors.isDark);
                      final formattedEnd = subject.endDate != null
                          ? TimeUtils.formatDateDdMmYyyy(subject.endDate!)
                          : '';
                      return Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Material(
                          color: colors.surface,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(color: colors.border),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: () => context.push(
                              '/subject-detail?id=${subject.id}',
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      color: subColor.withValues(
                                        alpha: colors.isDark ? 0.22 : 0.14,
                                      ),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Icon(
                                      subject.iconData,
                                      color: subColor,
                                      size: 18,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          subject.name,
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                            color: colors.textPrimary,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          formattedEnd.isNotEmpty
                                              ? l10n.studiesEndedOn(formattedEnd)
                                              : l10n.studiesPeriodEnded,
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: colors.isDark
                                                ? AppColors.warningOnDark
                                                : AppColors.warning,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  ElevatedButton.icon(
                                    onPressed: () => context.push(
                                      '/course-closure?onlyExpired=true',
                                    ),
                                    icon: const Icon(
                                      Icons.tune_rounded,
                                      size: 14,
                                    ),
                                    label: Text(l10n.studiesResolve),
                                    style: ElevatedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 8,
                                      ),
                                      textStyle: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                      ),
                                      minimumSize: const Size(0, 36),
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Icon(
                                    Icons.chevron_right_rounded,
                                    size: 18,
                                    color: colors.textMuted,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ],
                ),
                const SizedBox(height: 10),
              ],
              _buildCollapsibleSection(
                title: l10n.studiesSectionPaused,
                count: subjects.where((s) => s.isArchived).length,
                icon: SubjectStatus.inactive.icon,
                iconColor: SubjectStatus.inactive.accent(colors),
                isExpanded: _isInactiveExpanded,
                onToggle: () =>
                    setState(() => _isInactiveExpanded = !_isInactiveExpanded),
                children: [
                  if (subjects.where((s) => s.isArchived).isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(
                        l10n.studiesNoPaused,
                        style: TextStyle(
                          fontSize: 12,
                          color: colors.textSecondary,
                        ),
                      ),
                    )
                  else
                    ...subjects.where((s) => s.isArchived).map((subject) {
                      final summaryParts = <String>[
                        if (subject.code.isNotEmpty) subject.code,
                        TimeUtils.formatDurationHoursMinutes(
                          subject.totalStudySeconds,
                        ),
                        l10n.studiesPomosShort(subject.completedPomodoros),
                      ];
                      return Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Material(
                          color: colors.surface,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(color: colors.border),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: () => context.push(
                              '/subject-detail?id=${subject.id}',
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 9,
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 34,
                                    height: 34,
                                    decoration: BoxDecoration(
                                      color: colors.surfaceVariant,
                                      borderRadius: BorderRadius.circular(9),
                                    ),
                                    child: Icon(
                                      subject.iconData,
                                      color: colors.textMuted,
                                      size: 17,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          subject.name,
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                            color: colors.textPrimary,
                                          ),
                                        ),
                                        const SizedBox(height: 1),
                                        Text(
                                          summaryParts.join(' · '),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: colors.textSecondary,
                                            fontFeatures: const [
                                              FontFeature.tabularFigures(),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  TextButton.icon(
                                    onPressed: () {
                                      ref
                                          .read(subjectsProvider.notifier)
                                          .toggleArchive(subject.id);
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            l10n.studiesReactivatedSnackbar(
                                              subject.name,
                                            ),
                                          ),
                                          duration: const Duration(seconds: 2),
                                        ),
                                      );
                                    },
                                    style: TextButton.styleFrom(
                                      minimumSize: const Size(0, 36),
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 6,
                                      ),
                                    ),
                                    icon: const Icon(
                                      Icons.play_circle_outline_rounded,
                                      size: 15,
                                    ),
                                    label: Text(l10n.studiesReactivate),
                                  ),
                                  Icon(
                                    Icons.chevron_right_rounded,
                                    size: 18,
                                    color: colors.textMuted,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                ],
              ),
              const SizedBox(height: 10),
              _buildCollapsibleSection(
                title: l10n.studiesSectionPassed,
                count: subjects.where((s) => s.isPassed).length,
                icon: SubjectStatus.passed.icon,
                iconColor: SubjectStatus.passed.accent(colors),
                isExpanded: _isCompletedExpanded,
                onToggle: () => setState(
                    () => _isCompletedExpanded = !_isCompletedExpanded),
                children: [
                  if (subjects.where((s) => s.isPassed).isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(
                        l10n.studiesNoPassed,
                        style: TextStyle(
                          fontSize: 12,
                          color: colors.textSecondary,
                        ),
                      ),
                    )
                  else
                    ...subjects.where((s) => s.isPassed).map((subject) {
                      final summaryParts = <String>[
                        if (subject.code.isNotEmpty) subject.code,
                        TimeUtils.formatDurationHoursMinutes(
                          subject.totalStudySeconds,
                        ),
                        l10n.studiesPomosFull(subject.completedPomodoros),
                      ];
                      return Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Material(
                          color: colors.surface,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(color: colors.border),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: () => context.push(
                              '/subject-detail?id=${subject.id}',
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 9,
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 34,
                                    height: 34,
                                    decoration: BoxDecoration(
                                      color: SubjectStatus.passed
                                          .containerBg(colors),
                                      borderRadius: BorderRadius.circular(9),
                                    ),
                                    child: Icon(
                                      SubjectStatus.passed.icon,
                                      color:
                                          SubjectStatus.passed.accent(colors),
                                      size: 17,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          subject.name,
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                            color: colors.textPrimary,
                                          ),
                                        ),
                                        const SizedBox(height: 1),
                                        Text(
                                          summaryParts.join(' · '),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: colors.textSecondary,
                                            fontFeatures: const [
                                              FontFeature.tabularFigures(),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  TextButton.icon(
                                    onPressed: () {
                                      ref
                                          .read(subjectsProvider.notifier)
                                          .togglePassed(subject.id);
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            l10n.studiesReactivatedActiveSnackbar(
                                              subject.name,
                                            ),
                                          ),
                                          duration: const Duration(seconds: 2),
                                        ),
                                      );
                                    },
                                    style: TextButton.styleFrom(
                                      minimumSize: const Size(0, 36),
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 6,
                                      ),
                                    ),
                                    icon: const Icon(
                                      Icons.replay_rounded,
                                      size: 15,
                                    ),
                                    label: Text(l10n.subjectDetailUnmarkPassed),
                                  ),
                                  Icon(
                                    Icons.chevron_right_rounded,
                                    size: 18,
                                    color: colors.textMuted,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                ],
              ),
            ],
          ),
        ),
        ],
      ],
    );
  }

  Widget _buildAllSubjectsSections(
    BuildContext context,
    List<SubjectModel> sortedSubjects,
    List<AcademicEventModel> events,
    DateTime startOfWeek,
  ) {
    final l10n = context.l10n;
    // Every subject belongs to exactly one section (SubjectModel.status).
    List<SubjectModel> byStatus(SubjectStatus s) =>
        sortedSubjects.where((sub) => sub.status == s).toList();
    final sections = [
      (
        title: l10n.studiesSectionActive,
        icon: SubjectStatus.active.icon,
        iconColor: SubjectStatus.active.accent(colors),
        chipVariant: SubjectStatus.active.chipVariant,
        items: byStatus(SubjectStatus.active),
      ),
      (
        title: l10n.studiesSectionUpcoming,
        icon: SubjectStatus.upcoming.icon,
        iconColor: SubjectStatus.upcoming.accent(colors),
        chipVariant: SubjectStatus.upcoming.chipVariant,
        items: byStatus(SubjectStatus.upcoming)
          ..sort(SubjectModel.compareUpcomingByStartDateAsc),
      ),
      (
        title: l10n.studiesSectionPaused,
        icon: SubjectStatus.inactive.icon,
        iconColor: SubjectStatus.inactive.accent(colors),
        chipVariant: SubjectStatus.inactive.chipVariant,
        items: byStatus(SubjectStatus.inactive),
      ),
      (
        title: l10n.studiesSectionPassed,
        icon: SubjectStatus.passed.icon,
        iconColor: SubjectStatus.passed.accent(colors),
        chipVariant: SubjectStatus.passed.chipVariant,
        items: byStatus(SubjectStatus.passed),
      ),
      (
        title: l10n.studiesSectionExpired,
        icon: SubjectStatus.ended.icon,
        iconColor: SubjectStatus.ended.accent(colors),
        chipVariant: SubjectStatus.ended.chipVariant,
        items: byStatus(SubjectStatus.ended),
      ),
    ].where((section) => section.items.isNotEmpty).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < sections.length; i++) ...[
          _buildSectionHeader(
            title: sections[i].title,
            count: sections[i].items.length,
            icon: sections[i].icon,
            iconColor: sections[i].iconColor,
            chipVariant: sections[i].chipVariant,
            topPadding: i == 0 ? 4 : 20,
          ),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: sections[i].items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) => _buildSubjectCard(
              context,
              sections[i].items[index],
              events,
              startOfWeek,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildSectionHeader({
    required String title,
    required int count,
    required IconData icon,
    required Color iconColor,
    required AppChipVariant chipVariant,
    double topPadding = 20,
  }) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20, topPadding, 20, 12),
      child: Row(
        children: [
          Icon(
            icon,
            size: 18,
            color: iconColor,
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: colors.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          AppChip(
            label: '$count',
            variant: chipVariant,
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            borderRadius: BorderRadius.circular(8),
          ),
        ],
      ),
    );
  }

  int _daysUntil(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final local = date.toLocal();
    final target = DateTime(local.year, local.month, local.day);
    return target.difference(today).inDays;
  }

  Widget _buildSubjectCard(
    BuildContext context,
    SubjectModel subject,
    List<AcademicEventModel> events,
    DateTime startOfWeek,
  ) {
    final subColor = subject.status == SubjectStatus.inactive
        ? colors.textMuted
        : subject.displayColor(colors.isDark);
    final relatedEvents = events
        .where((e) => e.subjectId == subject.id && !e.isCompleted)
        .toList();
    final nextExam =
        relatedEvents.where((e) => e.type == EventType.exam).firstOrNull;
    final pendingDeliveries =
        relatedEvents.where((e) => e.type != EventType.exam).length;

    final allSessions = ref.watch(focusSessionsProvider);
    final enableWeeklyGoal =
        ref.watch(settingsProvider).enableSubjectWeeklyGoal;
    final weekSecs = allSessions
        .where(
          (s) =>
              s.subjectId == subject.id &&
              !s.completedAt.toLocal().isBefore(startOfWeek),
        )
        .fold<int>(0, (sum, s) => sum + s.durationSeconds);
    final weeklyTargetSecs = subject.weeklyGoalMinutes * 60;
    final weekProgress = weeklyTargetSecs > 0
        ? (weekSecs / weeklyTargetSecs).clamp(0.0, 1.0)
        : 0.0;

    final cardStatus = subject.status;
    final cardBg = cardStatus == SubjectStatus.inactive
        ? Color.alphaBlend(
            colors.surfaceVariant.withValues(alpha: colors.isDark ? 0.35 : 0.55),
            colors.surface,
          )
        : colors.surface;
    final cardBorderColor = cardStatus == SubjectStatus.ended
        ? SubjectStatus.ended.containerBorder(colors)
        : colors.border;

    return Material(
      color: cardBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: cardBorderColor,
          width: cardStatus == SubjectStatus.ended ? 1.4 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/subject-detail?id=${subject.id}'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: LayoutBuilder(
            builder: (context, cardConstraints) {
              final l10n = context.l10n;
              final isCompactCard = cardConstraints.maxWidth < 270;
              final status = subject.status;
              final String statusLabel;
              final IconData statusIcon;
              final AppChipVariant statusVariant;

              if (status == SubjectStatus.active) {
                statusLabel = TimeUtils.formatDurationHoursMinutes(
                  subject.totalStudySeconds,
                );
                statusIcon = Icons.access_time_rounded;
                statusVariant = AppChipVariant.info;
              } else {
                statusLabel = status.label(l10n, subject);
                statusIcon = status.icon;
                statusVariant = status.chipVariant;
              }

              final statusChip = AppChip(
                label: statusLabel,
                icon: statusIcon,
                variant: statusVariant,
                iconSize: 12,
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 4,
                ),
                borderRadius: BorderRadius.circular(10),
                textStyle: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              );

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: subColor.withValues(
                            alpha: colors.isDark ? 0.22 : 0.14,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          subject.iconData,
                          color: subColor,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              subject.name,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: colors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              subject.code.isNotEmpty
                                  ? '${subject.code} · ${subject.isAnnual ? l10n.studiesModalityAnnual : l10n.studiesModalitySemester}'
                                  : (subject.isAnnual
                                      ? l10n.studiesModalityAnnual
                                      : l10n.studiesModalitySemester),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: colors.textSecondary,
                              ),
                            ),
                            if (isCompactCard) ...[
                              const SizedBox(height: 6),
                              statusChip,
                            ],
                          ],
                        ),
                      ),
                      if (!isCompactCard) ...[
                        const SizedBox(width: 8),
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: cardConstraints.maxWidth * 0.4,
                          ),
                          child: statusChip,
                        ),
                      ],
                    ],
                  ),
                  if (subject.isExpired &&
                      !subject.isPassed &&
                      !subject.isArchived) ...[
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            subject.endDate != null
                                ? l10n.studiesEndedOn(
                                    TimeUtils.formatDateDdMmYyyy(
                                      subject.endDate!,
                                    ),
                                  )
                                : l10n.studiesPeriodEnded,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: status.accent(colors),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        TextButton.icon(
                          onPressed: () => context.push(
                            '/course-closure?onlyExpired=true',
                          ),
                          icon: const Icon(Icons.tune_rounded, size: 14),
                          label: Text(l10n.studiesResolveCourse),
                        ),
                      ],
                    ),
                  ] else if (status == SubjectStatus.upcoming ||
                      status == SubjectStatus.inactive ||
                      status == SubjectStatus.passed) ...[
                    const SizedBox(height: 10),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(status.icon, size: 14, color: status.accent(colors)),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            switch (status) {
                              SubjectStatus.upcoming => subject.startDate != null
                                  ? l10n.studiesCaptionUpcoming(
                                      TimeUtils.formatDateDdMmYyyy(
                                        subject.startDate!,
                                      ),
                                      _daysUntil(subject.startDate!),
                                    )
                                  : l10n.studiesStatusUpcoming,
                              SubjectStatus.inactive =>
                                l10n.studiesCaptionInactive,
                              _ => l10n.studiesCaptionPassed,
                            },
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: colors.textSecondary,
                              height: 1.3,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ] else if (enableWeeklyGoal &&
                      subject.isActive &&
                      weeklyTargetSecs > 0) ...[
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            l10n.studiesWeeklyGoalLine(
                              TimeUtils.formatDurationHoursMinutes(weekSecs),
                              TimeUtils.formatDurationHoursMinutes(
                                weeklyTargetSecs,
                              ),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: colors.textSecondary,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${(weekProgress * 100).round()}%',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: weekProgress >= 1.0
                                ? (colors.isDark
                                    ? AppColors.successOnDark
                                    : AppColors.success)
                                : subColor,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: weekProgress,
                        minHeight: 5,
                        backgroundColor: colors.surfaceVariant,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          weekProgress >= 1.0 ? AppColors.success : subColor,
                        ),
                      ),
                    ),
                  ],
                  if (status == SubjectStatus.upcoming &&
                      subject.endDate != null) ...[
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        AppChip(
                          label: l10n.subjectDetailEndsOn(
                            TimeUtils.formatEventDate(
                              subject.endDate!,
                              locale: l10n.localeName,
                            ),
                          ),
                          icon: Icons.event_outlined,
                          variant: AppChipVariant.neutral,
                          iconSize: 12,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ],
                    ),
                  ] else if (status != SubjectStatus.upcoming) ...[
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (status == SubjectStatus.passed ||
                            status == SubjectStatus.inactive ||
                            status == SubjectStatus.ended) ...[
                          AppChip(
                            label: TimeUtils.formatDurationHoursMinutes(
                              subject.totalStudySeconds,
                            ),
                            icon: Icons.access_time_rounded,
                            variant: status == SubjectStatus.inactive
                                ? AppChipVariant.neutral
                                : AppChipVariant.info,
                            iconSize: 12,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          AppChip(
                            label: l10n.studiesPomosFull(
                              subject.completedPomodoros,
                            ),
                            icon: Icons.timer_outlined,
                            variant: AppChipVariant.neutral,
                            iconSize: 12,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          if (status == SubjectStatus.ended &&
                              pendingDeliveries > 0)
                            AppChip(
                              label: l10n.studiesPendingDeliverables(
                                pendingDeliveries,
                              ),
                              icon: Icons.assignment_outlined,
                              variant: AppChipVariant.warning,
                              iconSize: 13,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 4,
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                          if (subject.lastStudiedAt != null)
                            Text(
                              l10n.studiesLastStudied(
                                TimeUtils.formatRelativeDate(
                                  subject.lastStudiedAt!,
                                  l10n: l10n,
                                ),
                              ),
                              style: TextStyle(
                                fontSize: 11,
                                color: colors.textSecondary,
                              ),
                            ),
                        ] else ...[
                          if (pendingDeliveries > 0)
                            AppChip(
                              label: l10n.studiesPendingDeliverables(
                                pendingDeliveries,
                              ),
                              icon: Icons.assignment_outlined,
                              variant: AppChipVariant.warning,
                              iconSize: 13,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 4,
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                          if (nextExam != null)
                            AppChip(
                              label: l10n.studiesExamChip(
                                TimeUtils.formatEventDate(
                                  nextExam.dueAt,
                                  locale: l10n.localeName,
                                ),
                              ),
                              icon: Icons.calendar_today_rounded,
                              variant: AppChipVariant.error,
                              iconSize: 12,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 4,
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                          if (pendingDeliveries == 0 && nextExam == null)
                            AppChip(
                              label: l10n.studiesAllCaughtUpChip,
                              icon: Icons.check_circle_outline_rounded,
                              variant: AppChipVariant.success,
                              iconSize: 13,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 4,
                              ),
                              borderRadius:
                                  const BorderRadius.all(Radius.circular(8)),
                            ),
                          if (subject.lastStudiedAt != null)
                            Text(
                              l10n.studiesLastStudied(
                                TimeUtils.formatRelativeDate(
                                  subject.lastStudiedAt!,
                                  l10n: l10n,
                                ),
                              ),
                              style: TextStyle(
                                fontSize: 11,
                                color: colors.textSecondary,
                              ),
                            ),
                        ],
                      ],
                    ),
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildCollapsibleSection({
    required String title,
    required int count,
    required IconData icon,
    required Color iconColor,
    required bool isExpanded,
    required VoidCallback onToggle,
    required List<Widget> children,
  }) {
    final effectiveColor = colors.isDark && iconColor == AppColors.indigo
        ? AppColors.indigoOnDark
        : (colors.isDark && iconColor == AppColors.teal
            ? AppColors.tealOnDark
            : iconColor);

    return Container(
      decoration: BoxDecoration(
        color: colors.surfaceVariant.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: onToggle,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: effectiveColor.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(icon, color: effectiveColor, size: 16),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Row(
                      children: [
                        Flexible(
                          child: Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: colors.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: colors.surface,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '$count',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: colors.textPrimary,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    isExpanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: colors.textSecondary,
                  ),
                ],
              ),
            ),
          ),
          if (isExpanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Column(children: children),
            ),
        ],
      ),
    );
  }

  Widget _buildEventsList(
    BuildContext context,
    List<AcademicEventModel> events,
    List<SubjectModel> activeSubjects,
  ) {
    final l10n = context.l10n;
    if (activeSubjects.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: AppEmptyState(
          icon: Icons.school_outlined,
          iconColor: AppColors.primary,
          title: l10n.studiesNoActiveTitle,
          description: l10n.studiesEventsNeedSubjectDesc,
          actionLabel: l10n.selectActivityCreateSubject,
          actionIcon: Icons.add_rounded,
          primaryAction: true,
          onAction: () => context.push('/create-subject'),
        ),
      );
    }

    var filtered = events.where((e) {
      if (e.isCompleted) return false;
      if (_eventFilter == 1) return e.type == EventType.exam;
      if (_eventFilter == 2) return e.type == EventType.assignment;
      if (_eventFilter == 3) return e.type == EventType.academicActivity;
      return true;
    }).toList();

    filtered.sort((a, b) => a.dueAt.compareTo(b.dueAt));

    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((e) {
        final query = _searchQuery.toLowerCase();
        return e.title.toLowerCase().contains(query) ||
            e.description.toLowerCase().contains(query);
      }).toList();
    }

    if (filtered.isEmpty) {
      final hasAnyFilter = _eventFilter != 0 || _searchQuery.isNotEmpty;
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: AppEmptyState(
          compact: true,
          icon: hasAnyFilter
              ? Icons.filter_list_off_rounded
              : Icons.task_alt_rounded,
          iconColor: hasAnyFilter ? AppColors.indigo : AppColors.teal,
          title: hasAnyFilter
              ? l10n.studiesNoFilteredEventsTitle
              : l10n.studiesNoPendingEventsTitle,
          description: hasAnyFilter
              ? l10n.studiesNoFilteredEventsDesc
              : l10n.studiesNoPendingEventsDesc,
          actionLabel: hasAnyFilter
              ? l10n.studiesClearFilters
              : l10n.studiesNewActivity,
          actionIcon:
              hasAnyFilter ? Icons.refresh_rounded : Icons.add_rounded,
          onAction: hasAnyFilter
              ? _clearFilters
              : () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    useSafeArea: true,
                    backgroundColor: Colors.transparent,
                    builder: (context) => const CreateEventSheet(),
                  );
                },
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: filtered.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final event = filtered[index];
        final subject = activeSubjects.firstWhere(
          (s) => s.id == event.subjectId,
          orElse: () => SubjectModel(
            id: '',
            name: context.l10n.commonGeneral,
            colorValue: AppColors.primary.toARGB32(),
          ),
        );

        final isExpanded = _expandedEvents.contains(event.id);

        return AcademicEventCard(
          key: ValueKey(event.id),
          event: event,
          subject: subject,
          initialExpanded: isExpanded,
          onToggleExpand: () {
            setState(() {
              if (isExpanded) {
                _expandedEvents.remove(event.id);
              } else {
                _expandedEvents.add(event.id);
              }
            });
          },
        );
      },
    );
  }
}
