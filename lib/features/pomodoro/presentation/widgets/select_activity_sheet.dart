import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/providers.dart';
import '../../../../core/theme/app_color_theme.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/utils/time_utils.dart';
import '../../../../shared/widgets/app_chip.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../academic_events/domain/academic_event_model.dart';
import '../../../academic_events/presentation/create_event_sheet.dart';
import '../../../subjects/domain/subject_model.dart';
import '../../domain/pomodoro_models.dart';

void showSelectActivitySheet(BuildContext context, WidgetRef ref) {
  final colors = context.colors;

  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: colors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _SelectActivitySheetContent(parentContext: context),
  );
}

class _SelectActivitySheetContent extends ConsumerStatefulWidget {
  final BuildContext parentContext;

  const _SelectActivitySheetContent({required this.parentContext});

  @override
  ConsumerState<_SelectActivitySheetContent> createState() =>
      _SelectActivitySheetContentState();
}

class _SelectActivitySheetContentState
    extends ConsumerState<_SelectActivitySheetContent> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String? _selectedSubjectFilterId;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _isSessionMidProgress(
    PomodoroStateModel pomodoro,
    UnboundedSessionState unbounded,
  ) {
    final pomoMidFocus =
        pomodoro.phase == PomodoroPhase.focus && !pomodoro.isIdle;
    final unboundedMid =
        unbounded.isRunning || unbounded.elapsedSeconds >= 60;
    return pomoMidFocus || unboundedMid;
  }

  Future<void> _selectTarget({
    required BuildContext sheetContext,
    required String? subjectId,
    required String? eventId,
    required String displayTitle,
    required bool isAlreadySelected,
  }) async {
    HapticFeedback.selectionClick();
    if (isAlreadySelected) {
      if (sheetContext.mounted) Navigator.pop(sheetContext);
      return;
    }

    final pomodoro = ref.read(pomodoroProvider);
    final unbounded = ref.read(unboundedSessionProvider);
    final wasMidSession = _isSessionMidProgress(pomodoro, unbounded);

    await ref
        .read(pomodoroProvider.notifier)
        .selectSubjectAndEvent(subjectId, eventId);
    await ref
        .read(unboundedSessionProvider.notifier)
        .selectSubjectAndEvent(subjectId, eventId);

    if (sheetContext.mounted) {
      Navigator.pop(sheetContext);
    }
    if (wasMidSession && widget.parentContext.mounted) {
      final l10n = widget.parentContext.l10n;
      ScaffoldMessenger.of(widget.parentContext)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(l10n.selectActivityContinuingIn(displayTitle)),
            duration: const Duration(seconds: 2),
          ),
        );
    }
  }

  Future<void> _openCreateActivity(
    BuildContext sheetContext, {
    String? preselectedSubjectId,
  }) async {
    HapticFeedback.selectionClick();
    FocusManager.instance.primaryFocus?.unfocus();
    final pomodoro = ref.read(pomodoroProvider);
    final unbounded = ref.read(unboundedSessionProvider);
    final wasMidSession = _isSessionMidProgress(pomodoro, unbounded);

    final created = await showModalBottomSheet<AcademicEventModel>(
      context: sheetContext,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CreateEventSheet(
        preselectedSubjectId: preselectedSubjectId,
      ),
    );

    if (created == null || !mounted) return;

    await ref
        .read(pomodoroProvider.notifier)
        .selectSubjectAndEvent(created.subjectId, created.id);
    await ref
        .read(unboundedSessionProvider.notifier)
        .selectSubjectAndEvent(created.subjectId, created.id);

    if (sheetContext.mounted) {
      Navigator.pop(sheetContext);
    }
    if (widget.parentContext.mounted) {
      final l10n = widget.parentContext.l10n;
      ScaffoldMessenger.of(widget.parentContext)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              wasMidSession
                  ? l10n.selectActivityContinuingIn(created.title)
                  : l10n.selectActivityCreatedLinked(created.title),
            ),
            duration: const Duration(seconds: 2),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final rawSubjects = ref
        .watch(subjectsProvider)
        .where((s) => s.isActive)
        .toList();
    final events = ref.watch(academicEventsProvider);
    final sessions = ref.watch(focusSessionsProvider);
    final settings = ref.watch(settingsProvider);
    final pomodoro = ref.watch(pomodoroProvider);
    final unbounded = ref.watch(unboundedSessionProvider);

    final isUnboundedActive = unbounded.isRunning
        ? true
        : (pomodoro.isRunning
            ? false
            : unbounded.selectedMode == ActiveSessionMode.unbounded);
    final activeSubjectId = isUnboundedActive
        ? (unbounded.activeSubjectId ?? pomodoro.activeSubjectId)
        : pomodoro.activeSubjectId;
    final activeEventId = isUnboundedActive
        ? (unbounded.activeEventId ?? pomodoro.activeEventId)
        : pomodoro.activeEventId;

    // Reset stale subject filter if subject became inactive/deleted
    final effectiveFilterSubjectId = (_selectedSubjectFilterId != null &&
            rawSubjects.any((s) => s.id == _selectedSubjectFilterId))
        ? _selectedSubjectFilterId
        : null;

    // Sort subjects: active subject first, then subjects with nearest due activity, then alphabetical
    final pendingBySubject = <String, List<AcademicEventModel>>{};
    for (final sub in rawSubjects) {
      final list = events
          .where((e) => e.subjectId == sub.id && !e.isCompleted)
          .toList()
        ..sort((a, b) {
          if (a.isPriority != b.isPriority) {
            return a.isPriority ? -1 : 1;
          }
          return a.dueAt.compareTo(b.dueAt);
        });
      pendingBySubject[sub.id] = list;
    }

    final subjects = List<SubjectModel>.of(rawSubjects)
      ..sort((a, b) {
        if (a.id == activeSubjectId && b.id != activeSubjectId) return -1;
        if (b.id == activeSubjectId && a.id != activeSubjectId) return 1;
        final aList = pendingBySubject[a.id] ?? const [];
        final bList = pendingBySubject[b.id] ?? const [];
        if (aList.isNotEmpty && bList.isEmpty) return -1;
        if (bList.isNotEmpty && aList.isEmpty) return 1;
        if (aList.isNotEmpty && bList.isNotEmpty) {
          final cmp = aList.first.dueAt.compareTo(bList.first.dueAt);
          if (cmp != 0) return cmp;
        }
        return a.name.toLowerCase().compareTo(b.name.toLowerCase());
      });

    final subjectsById = {for (final s in subjects) s.id: s};

    // Precompute dedicated seconds per activity for concise progress feedback
    final studiedSecondsByEvent = <String, int>{};
    for (final session in sessions) {
      final eid = session.academicEventId;
      if (eid != null && eid.isNotEmpty) {
        studiedSecondsByEvent[eid] =
            (studiedSecondsByEvent[eid] ?? 0) + session.durationSeconds;
      }
    }

    final totalPendingCount = pendingBySubject.values
        .fold<int>(0, (sum, list) => sum + list.length);
    final showSearchField = subjects.length > 2 || totalPendingCount > 3;

    final query = _searchQuery.trim().toLowerCase();
    final hasSearch = query.isNotEmpty;

    final accent = AppColors.primaryAdaptive(colors.isDark);
    final now = DateTime.now();

    // Urgent / Due soon shortlist (shown in "All" view without search when there are multiple subjects)
    final allPendingEvents = <AcademicEventModel>[
      for (final sub in subjects) ...(pendingBySubject[sub.id] ?? const []),
    ]..sort((a, b) {
        final aDays = TimeUtils.calendarDaysBetween(now, a.dueAt);
        final bDays = TimeUtils.calendarDaysBetween(now, b.dueAt);
        if (a.isPriority != b.isPriority && (aDays <= 7 || bDays <= 7)) {
          return a.isPriority ? -1 : 1;
        }
        return a.dueAt.compareTo(b.dueAt);
      });

    final dueSoonEvents = (!hasSearch &&
            effectiveFilterSubjectId == null &&
            subjects.length > 1)
        ? allPendingEvents.where((e) {
            final days = TimeUtils.calendarDaysBetween(now, e.dueAt);
            return days <= 5 || e.isPriority || e.id == activeEventId;
          }).take(3).toList()
        : const <AcademicEventModel>[];

    // Filtered subjects & events for the main list
    final visibleSubjects = subjects.where((sub) {
      if (effectiveFilterSubjectId != null &&
          sub.id != effectiveFilterSubjectId) {
        return false;
      }
      if (!hasSearch) return true;
      final subMatches = sub.name.toLowerCase().contains(query) ||
          sub.code.toLowerCase().contains(query);
      if (subMatches) return true;
      final subEvents = pendingBySubject[sub.id] ?? const [];
      return subEvents.any((e) => e.title.toLowerCase().contains(query));
    }).toList();

    final showGeneralFreeCard = effectiveFilterSubjectId == null &&
        (!hasSearch ||
            l10n.selectActivityFreeGeneral.toLowerCase().contains(query) ||
            l10n.homeFreeStudySession.toLowerCase().contains(query));

    final bottomSafePadding = MediaQuery.viewPaddingOf(context).bottom;

    return DraggableScrollableSheet(
      initialChildSize: 0.82,
      minChildSize: 0.5,
      maxChildSize: 0.94,
      expand: false,
      builder: (sheetContext, scrollController) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Drag handle + Header
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 12, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 38,
                        height: 4,
                        decoration: BoxDecoration(
                          color: colors.border,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.selectActivityTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: colors.textPrimary,
                            ),
                          ),
                        ),
                        if (subjects.isNotEmpty)
                          TextButton.icon(
                            onPressed: () => _openCreateActivity(
                              sheetContext,
                              preselectedSubjectId:
                                  effectiveFilterSubjectId ?? activeSubjectId,
                            ),
                            style: TextButton.styleFrom(
                              foregroundColor: accent,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              minimumSize: const Size(0, 36),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            icon: const Icon(Icons.add_rounded, size: 18),
                            label: Text(
                              l10n.commonAdd,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        IconButton(
                          tooltip: l10n.commonClose,
                          onPressed: () => Navigator.pop(sheetContext),
                          icon: Icon(
                            Icons.close_rounded,
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Search input (shown when catalog has enough items to benefit)
              if (showSearchField)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (val) => setState(() => _searchQuery = val),
                    textInputAction: TextInputAction.search,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: colors.textPrimary,
                    ),
                    decoration: InputDecoration(
                      isDense: true,
                      hintText: l10n.selectActivitySearchHint,
                      hintStyle: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                        color: colors.textMuted,
                      ),
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        size: 19,
                        color: colors.textMuted,
                      ),
                      prefixIconConstraints: const BoxConstraints(
                        minWidth: 38,
                        minHeight: 38,
                        maxHeight: 38,
                      ),
                      suffixIconConstraints: const BoxConstraints(
                        minWidth: 38,
                        minHeight: 38,
                        maxHeight: 38,
                      ),
                      suffixIcon: hasSearch
                          ? IconButton(
                              tooltip: l10n.studiesClearSearch,
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints.tightFor(
                                width: 38,
                                height: 38,
                              ),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _searchQuery = '');
                              },
                              icon: Icon(
                                Icons.close_rounded,
                                size: 18,
                                color: colors.textMuted,
                              ),
                            )
                          : null,
                      filled: true,
                      fillColor: colors.surfaceVariant,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: colors.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: colors.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: AppColors.primary,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                ),

              // Subject filter strip
              if (subjects.length > 1)
                SizedBox(
                  height: 40,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    scrollDirection: Axis.horizontal,
                    itemCount: subjects.length + 1,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, idx) {
                      if (idx == 0) {
                        final isSelected = effectiveFilterSubjectId == null;
                        return _SubjectFilterChip(
                          label: l10n.selectActivityFilterAll,
                          isSelected: isSelected,
                          color: accent,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(() => _selectedSubjectFilterId = null);
                          },
                        );
                      }
                      final sub = subjects[idx - 1];
                      final isSelected = effectiveFilterSubjectId == sub.id;
                      final subColor = sub.displayColor(colors.isDark);
                      final count = (pendingBySubject[sub.id] ?? const []).length;
                      return _SubjectFilterChip(
                        label: sub.code.isNotEmpty ? sub.code : sub.name,
                        count: count > 0 ? count : null,
                        icon: sub.iconData,
                        isSelected: isSelected,
                        color: subColor,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() {
                            _selectedSubjectFilterId =
                                isSelected ? null : sub.id;
                          });
                        },
                      );
                    },
                  ),
                ),

              const SizedBox(height: 8),
              Divider(height: 1, color: colors.border),

              // Main scrollable content
              if (subjects.isEmpty)
                Expanded(
                  child: ListView(
                    controller: scrollController,
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: EdgeInsets.fromLTRB(
                      20,
                      14,
                      20,
                      24 + bottomSafePadding,
                    ),
                    children: [
                      _GeneralFreeStudyTile(
                        isSelected: activeSubjectId == null,
                        onTap: () => _selectTarget(
                          sheetContext: sheetContext,
                          subjectId: null,
                          eventId: null,
                          displayTitle: l10n.homeFreeStudySession,
                          isAlreadySelected: activeSubjectId == null,
                        ),
                      ),
                      const SizedBox(height: 20),
                      AppEmptyState(
                        compact: true,
                        icon: Icons.school_outlined,
                        iconColor: AppColors.primary,
                        title: l10n.selectActivityNoSubjectsTitle,
                        description: l10n.selectActivityNoSubjectsDesc,
                        actionLabel: l10n.selectActivityCreateSubject,
                        primaryAction: true,
                        onAction: () {
                          Navigator.pop(sheetContext);
                          widget.parentContext.push('/create-subject');
                        },
                      ),
                    ],
                  ),
                )
              else if (visibleSubjects.isEmpty && !showGeneralFreeCard)
                Expanded(
                  child: ListView(
                    controller: scrollController,
                    padding: EdgeInsets.fromLTRB(
                      20,
                      28,
                      20,
                      24 + bottomSafePadding,
                    ),
                    children: [
                      AppEmptyState(
                        compact: true,
                        icon: Icons.search_off_rounded,
                        iconColor: colors.textSecondary,
                        title: l10n.selectActivityNoSearchResultsTitle,
                        description: l10n.selectActivityNoSearchResultsDesc,
                        actionLabel: l10n.studiesClearSearch,
                        actionIcon: Icons.filter_alt_off_rounded,
                        onAction: () {
                          _searchController.clear();
                          setState(() {
                            _searchQuery = '';
                            _selectedSubjectFilterId = null;
                          });
                        },
                      ),
                    ],
                  ),
                )
              else
                Expanded(
                  child: ListView(
                    controller: scrollController,
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: EdgeInsets.fromLTRB(
                      20,
                      14,
                      20,
                      24 + bottomSafePadding,
                    ),
                    children: [
                      // 1. General free session (no subject)
                      if (showGeneralFreeCard) ...[
                        _GeneralFreeStudyTile(
                          isSelected: activeSubjectId == null,
                          onTap: () => _selectTarget(
                            sheetContext: sheetContext,
                            subjectId: null,
                            eventId: null,
                            displayTitle: l10n.homeFreeStudySession,
                            isAlreadySelected: activeSubjectId == null,
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],

                      // 2. Due soon / priority shortlist (compact 3-up horizontal row for instant 1-tap switching)
                      if (dueSoonEvents.isNotEmpty) ...[
                        _SectionHeading(
                          title: l10n.selectActivitySectionDueSoon,
                        ),
                        const SizedBox(height: 8),
                        IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (var i = 0; i < dueSoonEvents.length; i++) ...[
                                if (i > 0) const SizedBox(width: 8),
                                Expanded(
                                  child: Builder(
                                    builder: (context) {
                                      final evt = dueSoonEvents[i];
                                      final sub = subjectsById[evt.subjectId];
                                      final isSelected =
                                          activeEventId == evt.id;
                                      return _DueSoonCompactCard(
                                        event: evt,
                                        subject: sub,
                                        isSelected: isSelected,
                                        studiedSeconds:
                                            studiedSecondsByEvent[evt.id] ?? 0,
                                        now: now,
                                        onTap: () => _selectTarget(
                                          sheetContext: sheetContext,
                                          subjectId: evt.subjectId,
                                          eventId: evt.id,
                                          displayTitle: evt.title,
                                          isAlreadySelected: isSelected,
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 30),
                      ],

                      // 3. Subjects and their pending activities (flat, scannable, 1-tap)
                      if (visibleSubjects.isNotEmpty) ...[
                        if (effectiveFilterSubjectId == null) ...[
                          _SectionHeading(
                            title: l10n.selectActivitySectionSubjects,
                          ),
                          const SizedBox(height: 8),
                        ],
                        for (var sIdx = 0;
                            sIdx < visibleSubjects.length;
                            sIdx++) ...[
                          if (sIdx > 0)
                            Padding(
                              padding: const EdgeInsets.only(top: 20, bottom: 10),
                              child: Divider(height: 1, color: colors.border),
                            ),
                          Builder(
                            builder: (context) {
                              final subject = visibleSubjects[sIdx];
                              final allSubEvents =
                                  pendingBySubject[subject.id] ?? const [];
                              final subMatchesQuery = !hasSearch ||
                                  subject.name.toLowerCase().contains(query) ||
                                  subject.code.toLowerCase().contains(query);
                              final filteredSubEvents = hasSearch &&
                                      !subMatchesQuery
                                  ? allSubEvents
                                      .where(
                                        (e) => e.title
                                            .toLowerCase()
                                            .contains(query),
                                      )
                                      .toList()
                                  : allSubEvents;

                              final isSubjectFreeSelected =
                                  activeSubjectId == subject.id &&
                                      activeEventId == null;
                              final hasSelectedEventInside =
                                  activeSubjectId == subject.id &&
                                      activeEventId != null;

                              return _SubjectGroupCard(
                                subject: subject,
                                events: filteredSubEvents,
                                activeEventId: activeEventId,
                                isSubjectFreeSelected: isSubjectFreeSelected,
                                isSubjectHighlighted: isSubjectFreeSelected ||
                                    hasSelectedEventInside,
                                separateFreeStudyButton:
                                    effectiveFilterSubjectId != null,
                                studiedSecondsByEvent: studiedSecondsByEvent,
                                use24HourFormat: settings.use24HourFormat,
                                now: now,
                                onSelectFreeSubject: () => _selectTarget(
                                  sheetContext: sheetContext,
                                  subjectId: subject.id,
                                  eventId: null,
                                  displayTitle: subject.name,
                                  isAlreadySelected: isSubjectFreeSelected,
                                ),
                                onSelectEvent: (evt) => _selectTarget(
                                  sheetContext: sheetContext,
                                  subjectId: subject.id,
                                  eventId: evt.id,
                                  displayTitle: evt.title,
                                  isAlreadySelected: activeEventId == evt.id,
                                ),
                                onCreateActivity: () => _openCreateActivity(
                                  sheetContext,
                                  preselectedSubjectId: subject.id,
                                ),
                              );
                            },
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
            ],
          );
        },
      );
  }
}

class _SectionHeading extends StatelessWidget {
  final String title;

  const _SectionHeading({
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Text(
      title,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w800,
        color: colors.textSecondary,
      ),
    );
  }
}

class _SubjectFilterChip extends StatelessWidget {
  final String label;
  final int? count;
  final IconData? icon;
  final bool isSelected;
  final Color color;
  final VoidCallback onTap;

  const _SubjectFilterChip({
    required this.label,
    required this.isSelected,
    required this.color,
    required this.onTap,
    this.count,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final bg = isSelected
        ? color.withValues(alpha: colors.isDark ? 0.24 : 0.14)
        : colors.surfaceVariant;
    final fg = isSelected ? color : colors.textSecondary;
    final border = isSelected ? color.withValues(alpha: 0.45) : colors.border;

    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      child: Material(
        color: bg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(11),
          side: BorderSide(color: border, width: isSelected ? 0.75 : 1),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(11),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 14, color: isSelected ? color : color),
                  const SizedBox(width: 6),
                ],
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 140),
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight:
                          isSelected ? FontWeight.w800 : FontWeight.w600,
                      color: isSelected ? fg : colors.textPrimary,
                    ),
                  ),
                ),
                if (count != null) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 1,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? color.withValues(alpha: colors.isDark ? 0.3 : 0.18)
                          : colors.surface,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '$count',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        color: isSelected ? fg : colors.textSecondary,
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

class _GeneralFreeStudyTile extends StatelessWidget {
  final bool isSelected;
  final VoidCallback onTap;

  const _GeneralFreeStudyTile({
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final accent = AppColors.primaryAdaptive(colors.isDark);

    return Semantics(
      button: true,
      selected: isSelected,
      label: l10n.selectActivityFreeGeneral,
      child: Material(
        color: isSelected
            ? (colors.isDark
                ? AppColors.primary.withValues(alpha: 0.2)
                : AppColors.primaryLight)
            : colors.surfaceVariant.withValues(alpha: 0.65),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: isSelected
                ? accent.withValues(alpha: colors.isDark ? 0.5 : 0.4)
                : colors.border,
            width: isSelected ? 0.75 : 1,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 50),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? accent.withValues(alpha: colors.isDark ? 0.25 : 0.14)
                          : colors.surface,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.timer_outlined,
                      size: 18,
                      color: isSelected ? accent : colors.textSecondary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l10n.selectActivityFreeGeneral,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight:
                            isSelected ? FontWeight.w800 : FontWeight.w700,
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    isSelected
                        ? Icons.check_circle_rounded
                        : Icons.chevron_right_rounded,
                    color: isSelected ? accent : colors.textMuted,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SubjectGroupCard extends StatelessWidget {
  final SubjectModel subject;
  final List<AcademicEventModel> events;
  final String? activeEventId;
  final bool isSubjectFreeSelected;
  final bool isSubjectHighlighted;
  final bool separateFreeStudyButton;
  final Map<String, int> studiedSecondsByEvent;
  final bool use24HourFormat;
  final DateTime now;
  final VoidCallback onSelectFreeSubject;
  final void Function(AcademicEventModel event) onSelectEvent;
  final VoidCallback onCreateActivity;

  const _SubjectGroupCard({
    required this.subject,
    required this.events,
    required this.activeEventId,
    required this.isSubjectFreeSelected,
    required this.isSubjectHighlighted,
    this.separateFreeStudyButton = false,
    required this.studiedSecondsByEvent,
    required this.use24HourFormat,
    required this.now,
    required this.onSelectFreeSubject,
    required this.onSelectEvent,
    required this.onCreateActivity,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final subColor = subject.displayColor(colors.isDark);
    final accent = AppColors.primaryAdaptive(colors.isDark);

    final headerContent = Padding(
      padding: EdgeInsets.fromLTRB(
        !separateFreeStudyButton && isSubjectFreeSelected ? 10 : 2,
        8,
        2,
        separateFreeStudyButton ? 8 : (isSubjectFreeSelected ? 8 : 13),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: subColor.withValues(
                alpha: colors.isDark ? 0.22 : 0.14,
              ),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(
              subject.iconData,
              color: subColor,
              size: 20,
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        subject.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                    if (subject.code.isNotEmpty) ...[
                      const SizedBox(width: 6),
                      AppChip(
                        label: subject.code,
                        variant: AppChipVariant.neutral,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        borderRadius: BorderRadius.circular(6),
                        textStyle: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  separateFreeStudyButton
                      ? (events.isNotEmpty
                          ? l10n.selectActivityPendingCount(events.length)
                          : l10n.selectActivityNoPending)
                      : (isSubjectFreeSelected
                          ? l10n.selectActivityGeneralOption
                          : '${l10n.selectActivityStudySubjectBtn} · ${events.isNotEmpty ? l10n.selectActivityPendingCount(events.length) : l10n.selectActivityNoPending}'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: !separateFreeStudyButton && isSubjectFreeSelected
                        ? FontWeight.w700
                        : FontWeight.w500,
                    color: !separateFreeStudyButton && isSubjectFreeSelected
                        ? subColor
                        : colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (!separateFreeStudyButton && isSubjectFreeSelected)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Icon(
                Icons.check_circle_rounded,
                color: subColor,
                size: 20,
              ),
            ),
          IconButton(
            tooltip: '${l10n.selectActivityNewActivity} · ${subject.name}',
            onPressed: onCreateActivity,
            visualDensity: VisualDensity.compact,
            icon: Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: colors.surfaceVariant,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.add_rounded,
                size: 17,
                color: subColor,
              ),
            ),
          ),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (separateFreeStudyButton) ...[
          headerContent,
          const SizedBox(height: 8),
          Semantics(
            button: true,
            selected: isSubjectFreeSelected,
            label: l10n.selectActivityFreeSubject(subject.name),
            child: Material(
              color: isSubjectFreeSelected
                  ? (colors.isDark
                      ? AppColors.primary.withValues(alpha: 0.2)
                      : AppColors.primaryLight)
                  : colors.surfaceVariant.withValues(
                      alpha: colors.isDark ? 0.55 : 0.7,
                    ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(
                  color: isSubjectFreeSelected
                      ? accent.withValues(alpha: colors.isDark ? 0.5 : 0.4)
                      : Colors.transparent,
                  width: 0.75,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onSelectFreeSubject,
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.timer_outlined,
                        size: 18,
                        color: isSubjectFreeSelected
                            ? accent
                            : colors.textSecondary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          l10n.selectActivityGeneralOption,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: colors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        isSubjectFreeSelected
                            ? Icons.check_circle_rounded
                            : Icons.play_circle_outline_rounded,
                        size: 20,
                        color:
                            isSubjectFreeSelected ? accent : colors.textMuted,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ] else
          // Tappable Subject Header -> 1-tap Free study in this subject
          Semantics(
            button: true,
            selected: isSubjectFreeSelected,
            label: l10n.selectActivityFreeSubject(subject.name),
            child: Material(
              color: isSubjectFreeSelected
                  ? subColor.withValues(alpha: colors.isDark ? 0.18 : 0.1)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onSelectFreeSubject,
                borderRadius: BorderRadius.circular(12),
                child: headerContent,
              ),
            ),
          ),

        // Pending activities directly visible without accordion hunting
        if (events.isNotEmpty) ...[
          const SizedBox(height: 6),
          Column(
            children: [
              for (var i = 0; i < events.length; i++) ...[
                if (i > 0) const SizedBox(height: 6),
                _ActivityOptionTile(
                  event: events[i],
                  subject: subject,
                  showSubjectLabel: false,
                  isSelected: activeEventId == events[i].id,
                  studiedSeconds:
                      studiedSecondsByEvent[events[i].id] ?? 0,
                  use24HourFormat: use24HourFormat,
                  now: now,
                  onTap: () => onSelectEvent(events[i]),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }
}

class _DueSoonCompactCard extends StatelessWidget {
  final AcademicEventModel event;
  final SubjectModel? subject;
  final bool isSelected;
  final int studiedSeconds;
  final DateTime now;
  final VoidCallback onTap;

  const _DueSoonCompactCard({
    required this.event,
    required this.subject,
    required this.isSelected,
    required this.studiedSeconds,
    required this.now,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final accent = AppColors.primaryAdaptive(colors.isDark);
    final typeColor = event.type.displayForegroundColor(colors.isDark);
    final typeBg = event.type.displayBackgroundColor(colors.isDark);

    final daysUntil = TimeUtils.calendarDaysBetween(now, event.dueAt);
    final isOverdue = event.dueAt.isBefore(now);
    final isDueSoon = !isOverdue && daysUntil <= 2;

    final Color dueColor = isOverdue
        ? AppColors.dangerAdaptive(colors.isDark)
        : (isDueSoon
            ? AppColors.warningAdaptive(colors.isDark)
            : colors.textSecondary);

    final String dueLabel = isOverdue
        ? l10n.selectActivityOverdueShort
        : TimeUtils.formatRelativeDate(
            event.dueAt,
            referenceDate: now,
            l10n: l10n,
          );

    final targetSeconds = event.targetMinutes * 60;
    final double? goalProgress = (event.hasGoal && targetSeconds > 0)
        ? (studiedSeconds / targetSeconds).clamp(0.0, 1.0)
        : null;

    return Semantics(
      button: true,
      selected: isSelected,
      label: event.title,
      child: Material(
        color: isSelected
            ? (colors.isDark
                ? AppColors.primary.withValues(alpha: 0.18)
                : AppColors.primaryLight)
            : colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: isSelected
                ? accent.withValues(alpha: colors.isDark ? 0.5 : 0.4)
                : colors.border,
            width: isSelected ? 0.75 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(9, 9, 9, 9),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        dueLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: isSelected ? accent : dueColor,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    if (isSelected) ...[
                      const SizedBox(width: 4),
                      Icon(
                        Icons.check_circle_rounded,
                        size: 16,
                        color: accent,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 6),
                Expanded(
                  child: Text(
                    event.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.25,
                      fontWeight: FontWeight.w800,
                      color: colors.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: typeBg,
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Text(
                          event.type.localizedDisplayName(l10n),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                            color: typeColor,
                          ),
                        ),
                      ),
                    ),
                    if (goalProgress != null) ...[
                      const SizedBox(width: 4),
                      Text(
                        '${(goalProgress * 100).round()}%',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: goalProgress >= 1.0
                              ? AppColors.successAdaptive(colors.isDark)
                              : colors.textSecondary,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ActivityOptionTile extends StatelessWidget {
  final AcademicEventModel event;
  final SubjectModel? subject;
  final bool showSubjectLabel;
  final bool isSelected;
  final int studiedSeconds;
  final bool use24HourFormat;
  final DateTime now;
  final VoidCallback onTap;

  const _ActivityOptionTile({
    required this.event,
    required this.subject,
    required this.showSubjectLabel,
    required this.isSelected,
    required this.studiedSeconds,
    required this.use24HourFormat,
    required this.now,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final accent = AppColors.primaryAdaptive(colors.isDark);
    final daysUntil = TimeUtils.calendarDaysBetween(now, event.dueAt);
    final isOverdue = event.dueAt.isBefore(now);
    final isDueSoon = !isOverdue && daysUntil <= 2;

    final Color dueColor = isOverdue
        ? AppColors.dangerAdaptive(colors.isDark)
        : (isDueSoon
            ? AppColors.warningAdaptive(colors.isDark)
            : colors.textSecondary);

    final String dueLabel = isOverdue
        ? '${l10n.selectActivityOverdueShort} ${TimeUtils.formatRelativeDate(event.dueAt, referenceDate: now, l10n: l10n).toLowerCase()}'
        : TimeUtils.formatRelativeDate(
            event.dueAt,
            referenceDate: now,
            l10n: l10n,
          );

    final targetSeconds = event.targetMinutes * 60;
    final double? goalProgress = (event.hasGoal && targetSeconds > 0)
        ? (studiedSeconds / targetSeconds).clamp(0.0, 1.0)
        : null;

    final String? progressText = (event.hasGoal && targetSeconds > 0)
        ? l10n.selectActivityProgressSummary(
            TimeUtils.formatDurationHoursMinutes(studiedSeconds),
            TimeUtils.formatDurationHoursMinutes(targetSeconds),
          )
        : null;

    return Semantics(
      button: true,
      selected: isSelected,
      label: event.title,
      child: Material(
        color: isSelected
            ? (colors.isDark
                ? AppColors.primary.withValues(alpha: 0.2)
                : AppColors.primaryLight)
            : colors.surfaceVariant.withValues(alpha: colors.isDark ? 0.55 : 0.7),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: isSelected ? accent.withValues(alpha: colors.isDark ? 0.5 : 0.4) : Colors.transparent,
            width: 0.75,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              event.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                                color: colors.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          AppChip(
                            label: event.type.localizedDisplayName(l10n),
                            variant: AppChipVariant.custom,
                            customBackgroundColor: event.type
                                .displayBackgroundColor(colors.isDark),
                            customForegroundColor: event.type
                                .displayForegroundColor(colors.isDark),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            borderRadius: BorderRadius.circular(5),
                            textStyle: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.schedule_rounded,
                                size: 12,
                                color: dueColor,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                dueLabel,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: isOverdue || isDueSoon
                                      ? FontWeight.w700
                                      : FontWeight.w600,
                                  color: dueColor,
                                ),
                              ),
                            ],
                          ),
                          if (progressText != null)
                            Text(
                              '· $progressText',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: colors.textSecondary,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                        ],
                      ),
                      if (goalProgress != null && studiedSeconds > 0) ...[
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(3),
                          child: LinearProgressIndicator(
                            value: goalProgress,
                            minHeight: 3.5,
                            backgroundColor: colors.border,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              goalProgress >= 1.0
                                  ? AppColors.successAdaptive(colors.isDark)
                                  : (subject?.displayColor(colors.isDark) ??
                                      accent),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  isSelected
                      ? Icons.check_circle_rounded
                      : Icons.play_circle_outline_rounded,
                  size: 20,
                  color: isSelected ? accent : colors.textMuted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
