import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:have_to_study/core/providers.dart';
import 'package:have_to_study/core/theme/app_theme.dart';
import 'package:have_to_study/data/database/app_database.dart';
import 'package:have_to_study/data/database/daos/academic_events_dao.dart';
import 'package:have_to_study/data/database/daos/focus_sessions_dao.dart';
import 'package:have_to_study/data/database/daos/pomodoro_dao.dart';
import 'package:have_to_study/data/database/daos/profile_dao.dart';
import 'package:have_to_study/data/database/daos/subjects_dao.dart';
import 'package:have_to_study/features/pomodoro/domain/pomodoro_models.dart';
import 'package:have_to_study/features/profile/domain/profile_model.dart';
import 'package:have_to_study/features/settings/domain/settings_models.dart';
import 'package:have_to_study/features/statistics/domain/total_statistics_calculator.dart';
import 'package:have_to_study/features/statistics/presentation/statistics_screen.dart';
import 'package:have_to_study/features/subjects/domain/subject_model.dart';
import 'package:have_to_study/l10n/generated/app_localizations.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({'has_completed_onboarding': true});
    await initializeDateFormatting('en', null);
    await initializeDateFormatting('es', null);
  });

  group('TotalStatisticsCalculator core calculations & edge cases', () {
    test('handles empty study history gracefully', () {
      final sub = SubjectModel(
        id: 'sub-1',
        name: 'Calculus',
        colorValue: 0xFF2563EB,
      );
      final metrics = TotalStatisticsCalculator.compute(
        sessions: const [],
        subjects: [sub],
        now: DateTime(2026, 5, 20, 12, 0),
      );

      expect(metrics.hasStudyHistory, isFalse);
      expect(metrics.hasRankedSubjectActivity, isFalse);
      expect(metrics.singleDayRecordSeconds, 0);
      expect(metrics.singleDayRecordDate, isNull);
      expect(metrics.bestWeekday, isNull);
      expect(metrics.bestWeekdayAverageSeconds, 0);
      expect(metrics.mostStudiedHour, isNull);
      expect(metrics.mostStudiedHourDayPercent, 0);
      expect(metrics.subjectRanking.length, 1);
      expect(metrics.subjectRanking.single.totalSeconds, 0);
    });

    test(
      'computes single-day record (splitting midnight sessions), best weekday average, most studied hour %, and full subject ranking',
      () {
        final subjects = [
          SubjectModel(id: 's1', name: 'Algorithms', colorValue: 0xFF2563EB),
          SubjectModel(id: 's2', name: 'Databases', colorValue: 0xFF16A34A),
          SubjectModel(id: 's3', name: 'Networks', colorValue: 0xFFD97706),
          SubjectModel(id: 's4', name: 'Physics', colorValue: 0xFF7C3AED),
        ];

        // Span: Monday 2026-05-04 through Sunday 2026-05-17 (exactly 2 full weeks -> 2 occurrences per weekday).
        // Active study days (4 days total):
        // 1) Mon May 4: 17:00-18:00 (3600s, s2)
        // 2) Tue May 5: 17:00-19:00 (7200s, s1) -> touches hours 17 and 18
        // 3) Tue May 12: 17:00-18:00 (3600s, s1) + 20:00-21:30 (5400s, s3) = 9000s (Single-Day Record!)
        // 4) Sat May 16 23:30 -> Sun May 17 00:30 (3600s, s2): splits 1800s on Sat (h=23) + 1800s on Sun (h=0)
        //    -> total active study days = 5 (May 4, May 5, May 12, May 16, May 17).
        //    -> hour 17 studied on 3 of 5 active days (60%).
        //    -> Tuesdays total = 7200 + 9000 = 16200s across 2 Tuesdays -> 8100s (2h 15m) avg!
        final sessions = [
          FocusSessionModel(
            id: 'f1',
            subjectId: 's2',
            startedAt: DateTime(2026, 5, 4, 17, 0),
            completedAt: DateTime(2026, 5, 4, 18, 0),
            durationSeconds: 3600,
          ),
          FocusSessionModel(
            id: 'f2',
            subjectId: 's1',
            startedAt: DateTime(2026, 5, 5, 17, 0),
            completedAt: DateTime(2026, 5, 5, 19, 0),
            durationSeconds: 7200,
          ),
          FocusSessionModel(
            id: 'f3',
            subjectId: 's1',
            startedAt: DateTime(2026, 5, 12, 17, 0),
            completedAt: DateTime(2026, 5, 12, 18, 0),
            durationSeconds: 3600,
          ),
          FocusSessionModel(
            id: 'f4',
            subjectId: 's3',
            startedAt: DateTime(2026, 5, 12, 20, 0),
            completedAt: DateTime(2026, 5, 12, 21, 30),
            durationSeconds: 5400,
          ),
          FocusSessionModel(
            id: 'f5',
            subjectId: 's2',
            startedAt: DateTime(2026, 5, 16, 23, 30),
            completedAt: DateTime(2026, 5, 17, 0, 30),
            durationSeconds: 3600,
          ),
        ];

        final metrics = TotalStatisticsCalculator.compute(
          sessions: sessions,
          subjects: subjects,
          now: DateTime(2026, 5, 17, 22, 0),
        );

        expect(metrics.singleDayRecordSeconds, 9000);
        expect(metrics.singleDayRecordDate, DateTime(2026, 5, 12));

        expect(metrics.bestWeekday, DateTime.tuesday);
        expect(metrics.bestWeekdayAverageSeconds, 8100);

        expect(metrics.totalActiveStudyDays, 5);
        expect(metrics.mostStudiedHour, 17);
        expect(metrics.mostStudiedHourDaysCount, 3);
        expect(metrics.mostStudiedHourDayPercent, 60);

        // Subject ranking: s1 (10800s), s2 (7200s), s3 (5400s), s4 (0s)
        expect(
          metrics.subjectRanking.map((r) => r.subject.id).toList(),
          ['s1', 's2', 's3', 's4'],
        );
        expect(
          metrics.subjectRanking.map((r) => r.totalSeconds).toList(),
          [10800, 7200, 5400, 0],
        );
      },
    );
  });

  testWidgets(
    'Total Statistics insights and progressive 10-batch Subject Ranking podium appear only on Total tab',
    (tester) async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final subjectsDao = SubjectsDao(db);
      final eventsDao = AcademicEventsDao(db);
      final sessionsDao = FocusSessionsDao(db);
      final pomodoroDao = PomodoroDao(db);
      final profileDao = ProfileDao(db);

      final now = DateTime.now();
      final baseDay = DateTime(now.year, now.month, now.day, 17, 0);

      // 26 subjects total: top 3 on podium + 23 remaining (10 + 10 + 3)
      final demoSubjects = List.generate(
        26,
        (i) => SubjectModel(
          id: 'sub-${i + 1}',
          name: 'Subject ${i + 1}',
          colorValue: 0xFF2563EB,
        ),
      );
      for (final s in demoSubjects) {
        await subjectsDao.insertSubject(s);
      }

      for (int i = 0; i < demoSubjects.length; i++) {
        final dur = (30 - i) * 300; // descending study time from sub-1..sub-26
        await sessionsDao.insertSession(
          FocusSessionModel(
            id: 'sess-$i',
            subjectId: demoSubjects[i].id,
            startedAt: baseDay.subtract(Duration(days: i, seconds: dur)),
            completedAt: baseDay.subtract(Duration(days: i)),
            durationSeconds: dur,
          ),
        );
      }

      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          subjectsProvider.overrideWith(
            (ref) => SubjectsNotifier(subjectsDao, demoSubjects, ref),
          ),
          academicEventsProvider.overrideWith(
            (ref) => AcademicEventsNotifier(eventsDao, const [], ref),
          ),
          focusSessionsProvider.overrideWith(
            (ref) => FocusSessionsNotifier(
              sessionsDao,
              [],
              ref,
            ),
          ),
          pomodoroProvider.overrideWith(
            (ref) => PomodoroNotifier(
              pomodoroDao,
              ref,
              PomodoroStateModel(),
            ),
          ),
          unboundedSessionProvider.overrideWith(
            (ref) => UnboundedSessionNotifier(ref, dao: pomodoroDao),
          ),
          settingsProvider.overrideWith(
            (ref) => SettingsNotifier(
              pomodoroDao,
              PomodoroSettingsModel(),
              ref,
            ),
          ),
          profileProvider.overrideWith(
            (ref) => ProfileNotifier(profileDao, StudentProfileModel()),
          ),
        ],
      );
      addTearDown(container.dispose);
      await container.read(focusSessionsProvider.notifier).reload();

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            locale: const Locale('en', 'US'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            theme: AppTheme.lightTheme,
            home: const StatisticsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Default tab is Week -> Total-only widgets must NOT appear
      expect(
        find.byKey(const ValueKey('total-stats-single-day-record')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('total-stats-subject-ranking-card')),
        findsNothing,
      );

      // Switch to Month tab -> Total-only widgets still must NOT appear
      await tester.tap(find.text('Month'));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('total-stats-single-day-record')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('total-stats-subject-ranking-card')),
        findsNothing,
      );

      // Switch to All-time (Total) tab -> all 4 metrics appear
      await tester.tap(find.text('All-time'));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('total-stats-single-day-record')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('total-stats-best-weekday')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('total-stats-most-studied-hour')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('total-stats-subject-ranking-card')),
        findsOneWidget,
      );

      // Podium shows top 3; #4..#26 are collapsed initially
      expect(find.byKey(const ValueKey('podium-rank-1')), findsOneWidget);
      expect(find.byKey(const ValueKey('podium-rank-2')), findsOneWidget);
      expect(find.byKey(const ValueKey('podium-rank-3')), findsOneWidget);
      expect(find.byKey(const ValueKey('ranking-row-4')), findsNothing);
      expect(find.text('Show 10 more'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('total-stats-ranking-collapse')),
        findsNothing,
      );

      final showMoreFinder =
          find.byKey(const ValueKey('total-stats-ranking-show-more'));
      final collapseFinder =
          find.byKey(const ValueKey('total-stats-ranking-collapse'));

      // 1st expansion -> reveals positions 4..13
      await tester.ensureVisible(showMoreFinder);
      await tester.tap(showMoreFinder);
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('ranking-row-4')), findsOneWidget);
      expect(find.byKey(const ValueKey('ranking-row-13')), findsOneWidget);
      expect(find.byKey(const ValueKey('ranking-row-14')), findsNothing);
      expect(find.text('Show 10 more'), findsOneWidget);
      expect(collapseFinder, findsOneWidget);

      // 2nd expansion -> reveals positions 14..23
      await tester.ensureVisible(showMoreFinder);
      await tester.tap(showMoreFinder);
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('ranking-row-14')), findsOneWidget);
      expect(find.byKey(const ValueKey('ranking-row-23')), findsOneWidget);
      expect(find.byKey(const ValueKey('ranking-row-24')), findsNothing);
      expect(find.text('Show 3 more'), findsOneWidget);
      expect(collapseFinder, findsOneWidget);

      // 3rd expansion -> reveals remaining positions 24..26 and hides expansion button
      await tester.ensureVisible(showMoreFinder);
      await tester.tap(showMoreFinder);
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('ranking-row-24')), findsOneWidget);
      expect(find.byKey(const ValueKey('ranking-row-26')), findsOneWidget);
      expect(showMoreFinder, findsNothing);
      expect(collapseFinder, findsOneWidget);

      // Collapse -> returns back to top 3 podium only
      await tester.ensureVisible(collapseFinder);
      await tester.tap(collapseFinder);
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('ranking-row-4')), findsNothing);
      expect(showMoreFinder, findsOneWidget);
      expect(find.text('Show 10 more'), findsOneWidget);
      expect(collapseFinder, findsNothing);
    },
  );
}
