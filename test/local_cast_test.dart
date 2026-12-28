import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:have_to_study/core/providers.dart';
import 'package:have_to_study/core/services/audio_feedback_service.dart';
import 'package:have_to_study/core/services/notification_service.dart';
import 'package:have_to_study/data/database/app_database.dart';
import 'package:have_to_study/data/database/daos/academic_events_dao.dart';
import 'package:have_to_study/data/database/daos/focus_sessions_dao.dart';
import 'package:have_to_study/data/database/daos/pomodoro_dao.dart';
import 'package:have_to_study/data/database/daos/profile_dao.dart';
import 'package:have_to_study/data/database/daos/subjects_dao.dart';
import 'package:have_to_study/features/academic_events/domain/academic_event_model.dart';
import 'package:have_to_study/features/local_cast/application/local_cast_notifier.dart';
import 'package:have_to_study/features/local_cast/domain/local_cast_models.dart';
import 'package:have_to_study/features/pomodoro/domain/pomodoro_models.dart';
import 'package:have_to_study/features/subjects/domain/subject_model.dart';

class _RealHttpOverrides extends HttpOverrides {}

class _NoopNotificationService implements NotificationService {
  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}

class _NoopAudioService implements AudioFeedbackService {
  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}

Future<({int statusCode, Map<String, dynamic> body})> _postJson(
  Uri uri,
  Map<String, dynamic> payload, {
  String? origin,
}) async {
  final client = HttpClient();
  try {
    final req = await client.postUrl(uri);
    req.headers.contentType = ContentType.json;
    if (origin != null) {
      req.headers.set('Origin', origin);
    }
    req.write(jsonEncode(payload));
    final res = await req.close();
    final text = await utf8.decoder.bind(res).join();
    final decoded = text.isNotEmpty
        ? Map<String, dynamic>.from(jsonDecode(text) as Map)
        : <String, dynamic>{};
    return (statusCode: res.statusCode, body: decoded);
  } finally {
    client.close(force: true);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    HttpOverrides.global = _RealHttpOverrides();
    SharedPreferences.setMockInitialValues({'has_completed_onboarding': true});
    await initializeDateFormatting('en', null);
  });

  Future<ProviderContainer> createContainer(AppDatabase db) async {
    final subjectsDao = SubjectsDao(db);
    final eventsDao = AcademicEventsDao(db);
    final sessionsDao = FocusSessionsDao(db);
    final pomodoroDao = PomodoroDao(db);
    final profileDao = ProfileDao(db);

    await subjectsDao.insertSubject(
      SubjectModel(
        id: 'sub-alg',
        name: 'Algorithms',
        code: 'CS201',
        colorValue: 0xFF4F46E5,
      ),
    );
    await eventsDao.insertEvent(
      AcademicEventModel(
        id: 'evt-midterm',
        subjectId: 'sub-alg',
        title: 'Midterm Exam',
        type: EventType.exam,
        dueAt: DateTime.now().add(const Duration(days: 5)),
      ),
    );

    final initialSubjects = await subjectsDao.getAllSubjects();
    final initialEvents = await eventsDao.getAllEvents();
    final initialSessions = await sessionsDao.getAllSessions();
    final initialPomodoro =
        await pomodoroDao.getStateWithDeterministicRecovery();
    final initialUnbounded =
        await pomodoroDao.getUnboundedStateWithRecovery();
    final initialSettings = await pomodoroDao.getSettings();
    final initialProfile = await profileDao.getProfile();

    return ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        notificationServiceProvider
            .overrideWithValue(_NoopNotificationService()),
        audioFeedbackServiceProvider.overrideWithValue(_NoopAudioService()),
        subjectsProvider.overrideWith(
          (ref) => SubjectsNotifier(subjectsDao, initialSubjects, ref),
        ),
        academicEventsProvider.overrideWith(
          (ref) => AcademicEventsNotifier(eventsDao, initialEvents, ref),
        ),
        focusSessionsProvider.overrideWith(
          (ref) => FocusSessionsNotifier(sessionsDao, initialSessions, ref),
        ),
        pomodoroProvider.overrideWith(
          (ref) => PomodoroNotifier(pomodoroDao, ref, initialPomodoro),
        ),
        unboundedSessionProvider.overrideWith(
          (ref) => UnboundedSessionNotifier(
            ref,
            dao: pomodoroDao,
            initial: initialUnbounded,
          ),
        ),
        settingsProvider.overrideWith(
          (ref) => SettingsNotifier(pomodoroDao, initialSettings, ref),
        ),
        profileProvider.overrideWith(
          (ref) => ProfileNotifier(profileDao, initialProfile),
        ),
      ],
    );
  }

  group('LocalCastSecurity', () {
    test('allows only private LAN / loopback IPs and blocks public IPs', () {
      expect(
        LocalCastSecurity.isAllowedLanAddress(InternetAddress('127.0.0.1')),
        isTrue,
      );
      expect(
        LocalCastSecurity.isAllowedLanAddress(InternetAddress('192.168.1.42')),
        isTrue,
      );
      expect(
        LocalCastSecurity.isAllowedLanAddress(InternetAddress('10.0.0.15')),
        isTrue,
      );
      expect(
        LocalCastSecurity.isAllowedLanAddress(InternetAddress('172.16.5.10')),
        isTrue,
      );
      expect(
        LocalCastSecurity.isAllowedLanAddress(
          InternetAddress('::ffff:192.168.0.5'),
        ),
        isTrue,
      );

      expect(
        LocalCastSecurity.isAllowedLanAddress(InternetAddress('8.8.8.8')),
        isFalse,
      );
      expect(
        LocalCastSecurity.isAllowedLanAddress(InternetAddress('172.32.0.1')),
        isFalse,
      );
      expect(
        LocalCastSecurity.isAllowedLanAddress(
          InternetAddress('2001:4860:4860::8888'),
        ),
        isFalse,
      );
    });

    test('validates same-host Origin header against CSWSH', () {
      expect(
        LocalCastSecurity.isAllowedSameHostOrigin(
          'http://192.168.1.42:8787',
          '192.168.1.42:8787',
        ),
        isTrue,
      );
      expect(
        LocalCastSecurity.isAllowedSameHostOrigin(null, '192.168.1.42:8787'),
        isTrue,
      );
      expect(
        LocalCastSecurity.isAllowedSameHostOrigin(
          'https://evil.example.com',
          '192.168.1.42:8787',
        ),
        isFalse,
      );
    });
  });

  group('LocalCast bidirectional sync and pairing security', () {
    test('enforces PIN pairing, rate limits failures, and syncs bidirectionally',
        () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(() async => db.close());
      final container = await createContainer(db);
      addTearDown(container.dispose);

      final castNotifier = container.read(localCastProvider.notifier);
      final started = await castNotifier.startServer(
        preferredPort: 0,
        bindAddress: InternetAddress.loopbackIPv4,
        overrideDisplayIp: '127.0.0.1',
      );
      expect(started, isTrue);

      final castState = container.read(localCastProvider);
      final baseUrl = castState.serverUrl!;
      final pin = castState.pairingPin!;
      expect(pin.length, 3);

      // 1. Cross-origin pairing attempt is blocked (403)
      final crossOriginRes = await _postJson(
        Uri.parse('$baseUrl/api/pair'),
        {'pin': pin, 'deviceName': 'Evil Tab'},
        origin: 'https://attacker.invalid',
      );
      expect(crossOriginRes.statusCode, HttpStatus.forbidden);

      // 2. Unpaired WebSocket connection is rejected (401)
      await expectLater(
        WebSocket.connect('${baseUrl.replaceFirst('http', 'ws')}/ws?token=bad'),
        throwsA(isA<WebSocketException>()),
      );

      // 3. Valid PIN pairing succeeds and returns token
      final pairRes = await _postJson(
        Uri.parse('$baseUrl/api/pair'),
        {'pin': pin, 'deviceName': 'Test Laptop'},
      );
      expect(pairRes.statusCode, HttpStatus.ok);
      final token = pairRes.body['token'] as String;
      final clientId = pairRes.body['clientId'] as String;
      expect(token.length, 64);

      // 4. Connect WebSocket and verify bidirectional sync
      final ws = await WebSocket.connect(
        '${baseUrl.replaceFirst('http', 'ws')}/ws?token=$token',
      );
      addTearDown(() async => ws.close());

      final messages = StreamQueueLike(ws);
      final initialMsg = await messages.nextJson();
      expect(initialMsg['type'], 'state');
      expect((initialMsg['data'] as Map)['mode'], 'pomodoro');

      // Changing Pomodoro duration in settings updates remainingMs, remainingSeconds, and totalSeconds
      ws.add(
        jsonEncode({
          'type': 'command',
          'action': 'update_settings',
          'payload': {'focusMinutes': 40},
        }),
      );
      final updatedSettingsSnap = await messages.waitUntilState(
        (s) =>
            (s['settings'] as Map)['focusMinutes'] == 40 &&
            (s['pomodoro'] as Map)['totalSeconds'] == 40 * 60,
      );
      final updatedPomo = updatedSettingsSnap['pomodoro'] as Map;
      expect(updatedPomo['remainingSeconds'], 40 * 60);
      expect(updatedPomo['remainingMs'], 40 * 60 * 1000);

      // Web -> Mobile: Select activity & start Pomodoro
      ws.add(
        jsonEncode({
          'type': 'command',
          'action': 'select_activity',
          'payload': {'subjectId': 'sub-alg', 'eventId': 'evt-midterm'},
        }),
      );
      await messages.waitUntilState(
        (s) => (s['activeEvent'] as Map?)?['id'] == 'evt-midterm',
      );
      expect(container.read(pomodoroProvider).activeSubjectId, 'sub-alg');
      expect(container.read(pomodoroProvider).activeEventId, 'evt-midterm');

      ws.add(
        jsonEncode({'type': 'command', 'action': 'start_or_resume_pomodoro'}),
      );
      await messages.waitUntilState(
        (s) => (s['pomodoro'] as Map)['status'] == 'running',
      );
      expect(container.read(pomodoroProvider).isRunning, isTrue);

      // Mobile -> Web: Skip to break ("Go to break") on mobile updates web
      container.read(pomodoroProvider.notifier).skipToNextPhase();
      final breakSnapshot = await messages.waitUntilState(
        (s) => (s['pomodoro'] as Map)['phase'] == 'shortBreak',
      );
      expect((breakSnapshot['pomodoro'] as Map)['phase'], 'shortBreak');

      // Natural completion of a break broadcasts `phase_completed` to desktop OS
      await PomodoroDao(db).persistState(
        state: PomodoroStateModel(
          phase: PomodoroPhase.shortBreak,
          status: PomodoroStatus.running,
          remainingSeconds: 5 * 60,
          totalSeconds: 5 * 60,
          currentCycle: 1,
          cyclesBeforeLongBreak: 4,
          activeSubjectId: 'sub-alg',
        ),
        lastResumedAt: DateTime.now().subtract(
          const Duration(minutes: 5, seconds: 2),
        ),
      );
      await container.read(pomodoroProvider.notifier).reload();
      final breakCompletedEvt = await messages.waitUntilMessage(
        (m) =>
            m['type'] == 'phase_completed' &&
            m['completedPhase'] == 'shortBreak',
      );
      expect(breakCompletedEvt['title'], isNotEmpty);

      // Web -> Mobile: Switch to Unbounded & start stopwatch
      ws.add(
        jsonEncode({
          'type': 'command',
          'action': 'set_mode',
          'payload': {'mode': 'unbounded'},
        }),
      );
      ws.add(
        jsonEncode({'type': 'command', 'action': 'start_or_resume_unbounded'}),
      );
      await messages.waitUntilState(
        (s) => s['mode'] == 'unbounded' && (s['unbounded'] as Map)['isRunning'] == true,
      );
      expect(container.read(unboundedSessionProvider).isRunning, isTrue);

      // Web -> Mobile: Pause & Reset unbounded
      ws.add(jsonEncode({'type': 'command', 'action': 'pause_unbounded'}));
      await messages.waitUntilState(
        (s) => (s['unbounded'] as Map)['isRunning'] == false,
      );
      expect(container.read(unboundedSessionProvider).isPaused, isTrue);

      ws.add(jsonEncode({'type': 'command', 'action': 'reset_unbounded'}));
      await messages.waitUntilState(
        (s) => (s['unbounded'] as Map)['elapsedSeconds'] == 0 &&
            (s['unbounded'] as Map)['isPaused'] == false,
      );

      // 5. Revoking client on mobile disconnects WebSocket and invalidates token
      await castNotifier.disconnectClient(clientId);
      await expectLater(
        WebSocket.connect(
          '${baseUrl.replaceFirst('http', 'ws')}/ws?token=$token',
        ),
        throwsA(isA<WebSocketException>()),
      );

      // 6. Rate limiting after 5 wrong PIN attempts returns 429
      for (var i = 0; i < 5; i++) {
        final bad = await _postJson(
          Uri.parse('$baseUrl/api/pair'),
          {'pin': '000'},
        );
        expect(bad.statusCode, HttpStatus.unauthorized);
      }
      final throttled = await _postJson(
        Uri.parse('$baseUrl/api/pair'),
        {'pin': pin},
      );
      expect(throttled.statusCode, HttpStatus.tooManyRequests);

      // Mobile sound muting during Local Cast is enabled by default
      expect(
        container.read(settingsProvider).muteMobileSoundsDuringLocalCast,
        isTrue,
      );
      expect(container.read(isLocalCastActiveProvider), isTrue);

      await castNotifier.stopServer();
      expect(container.read(isLocalCastActiveProvider), isFalse);
    });
  });
}

class StreamQueueLike {
  final List<Map<String, dynamic>> _buffer = [];
  final List<Completer<Map<String, dynamic>>> _waiters = [];

  StreamQueueLike(WebSocket ws) {
    ws.listen((dynamic raw) {
      if (raw is! String) return;
      final decoded = Map<String, dynamic>.from(jsonDecode(raw) as Map);
      if (_waiters.isNotEmpty) {
        _waiters.removeAt(0).complete(decoded);
      } else {
        _buffer.add(decoded);
      }
    });
  }

  Future<Map<String, dynamic>> nextJson() {
    if (_buffer.isNotEmpty) {
      return Future.value(_buffer.removeAt(0));
    }
    final c = Completer<Map<String, dynamic>>();
    _waiters.add(c);
    return c.future.timeout(const Duration(seconds: 3));
  }

  Future<Map<String, dynamic>> waitUntilMessage(
    bool Function(Map<String, dynamic> message) predicate,
  ) async {
    final deadline = DateTime.now().add(const Duration(seconds: 3));
    while (DateTime.now().isBefore(deadline)) {
      final msg = await nextJson();
      if (predicate(msg)) return msg;
    }
    throw TimeoutException('Timed out waiting for matching LocalCast message');
  }

  Future<Map<String, dynamic>> waitUntilState(
    bool Function(Map<String, dynamic> stateData) predicate,
  ) async {
    final deadline = DateTime.now().add(const Duration(seconds: 3));
    while (DateTime.now().isBefore(deadline)) {
      final msg = await nextJson();
      if (msg['type'] == 'state' && msg['data'] is Map) {
        final data = Map<String, dynamic>.from(msg['data'] as Map);
        if (predicate(data)) return data;
      }
    }
    throw TimeoutException('Timed out waiting for matching LocalCast state');
  }
}
