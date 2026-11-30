import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:have_to_study/data/database/app_database.dart';
import 'package:have_to_study/data/database/daos/academic_events_dao.dart';
import 'package:have_to_study/data/database/daos/focus_sessions_dao.dart';
import 'package:have_to_study/data/database/daos/pomodoro_dao.dart';
import 'package:have_to_study/data/database/daos/profile_dao.dart';
import 'package:have_to_study/data/database/daos/subjects_dao.dart';
import 'package:have_to_study/data/demo/demo_data_seeder.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('DemoDataSeeder populates realistic academic demo data in debug mode', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(() async => db.close());

    await DemoDataSeeder.seedDatabase(db);

    final subjects = await SubjectsDao(db).getAllSubjects();
    final events = await AcademicEventsDao(db).getAllEvents();
    final sessions = await FocusSessionsDao(db).getAllSessions();
    final profile = await ProfileDao(db).getProfile();
    final pomodoroState =
        await PomodoroDao(db).getStateWithDeterministicRecovery();
    final prefs = await SharedPreferences.getInstance();

    expect(subjects.length, 6);
    expect(subjects.where((s) => s.isActive).length, 4);
    expect(events.length, 7);
    expect(sessions.length, 25);
    expect(profile.displayName, 'Lucía Martín');
    expect(pomodoroState.activeSubjectId, 'demo-sub-eda');
    expect(pomodoroState.activeEventId, 'demo-evt-eda-exam');
    expect(prefs.getBool('has_completed_onboarding'), isTrue);
  });
}
