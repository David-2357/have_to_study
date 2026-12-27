import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:have_to_study/features/local_cast/domain/local_cast_youtube_logic.dart';
import 'package:have_to_study/features/local_cast/services/local_cast_server.dart';
import 'package:have_to_study/features/local_cast/services/local_cast_web_app.dart';

class _RealHttpOverrides extends HttpOverrides {}

void main() {
  setUpAll(() {
    HttpOverrides.global = _RealHttpOverrides();
  });

  group('LocalCastYoutubeUrlParser', () {
    test('parses standard watch, youtu.be, shorts, live, embed, and mobile URLs',
        () {
      final watch = LocalCastYoutubeUrlParser.parse(
        'https://www.youtube.com/watch?v=jfKfPfyJRdk&t=1m30s',
      );
      expect(watch, isNotNull);
      expect(watch!.videoId, 'jfKfPfyJRdk');
      expect(watch.isPlaylist, isFalse);
      expect(watch.startSeconds, 90);
      expect(watch.normalizedUrl, 'https://www.youtube.com/watch?v=jfKfPfyJRdk');

      final shortLink = LocalCastYoutubeUrlParser.parse(
        'youtu.be/jfKfPfyJRdk?t=45',
      );
      expect(shortLink, isNotNull);
      expect(shortLink!.videoId, 'jfKfPfyJRdk');
      expect(shortLink.startSeconds, 45);

      final shorts = LocalCastYoutubeUrlParser.parse(
        'https://youtube.com/shorts/jfKfPfyJRdk',
      );
      expect(shorts?.videoId, 'jfKfPfyJRdk');

      final live = LocalCastYoutubeUrlParser.parse(
        'https://m.youtube.com/live/jfKfPfyJRdk',
      );
      expect(live?.videoId, 'jfKfPfyJRdk');

      final embed = LocalCastYoutubeUrlParser.parse(
        'https://www.youtube-nocookie.com/embed/jfKfPfyJRdk?start=120',
      );
      expect(embed?.videoId, 'jfKfPfyJRdk');
      expect(embed?.startSeconds, 120);
    });

    test('parses playlist URLs and combined video+playlist URLs with index', () {
      final plOnly = LocalCastYoutubeUrlParser.parse(
        'https://www.youtube.com/playlist?list=PLMC9KNkIncKtPzgY-5rmhvj7fax8fdxoj',
      );
      expect(plOnly, isNotNull);
      expect(plOnly!.hasVideo, isFalse);
      expect(plOnly.isPlaylist, isTrue);
      expect(plOnly.playlistId, 'PLMC9KNkIncKtPzgY-5rmhvj7fax8fdxoj');
      expect(
        plOnly.normalizedUrl,
        'https://www.youtube.com/playlist?list=PLMC9KNkIncKtPzgY-5rmhvj7fax8fdxoj',
      );

      final combined = LocalCastYoutubeUrlParser.parse(
        'https://music.youtube.com/watch?v=jfKfPfyJRdk&list=PLMC9KNkIncKtPzgY-5rmhvj7fax8fdxoj&index=3',
      );
      expect(combined, isNotNull);
      expect(combined!.videoId, 'jfKfPfyJRdk');
      expect(combined.playlistId, 'PLMC9KNkIncKtPzgY-5rmhvj7fax8fdxoj');
      expect(combined.playlistIndex, 2);
      expect(
        combined.normalizedUrl,
        'https://www.youtube.com/watch?v=jfKfPfyJRdk&list=PLMC9KNkIncKtPzgY-5rmhvj7fax8fdxoj',
      );
    });

    test('rejects invalid URLs, non-YouTube domains, and malformed IDs', () {
      expect(LocalCastYoutubeUrlParser.parse(''), isNull);
      expect(LocalCastYoutubeUrlParser.parse('not a url'), isNull);
      expect(
        LocalCastYoutubeUrlParser.parse('https://vimeo.com/123456789'),
        isNull,
      );
      expect(
        LocalCastYoutubeUrlParser.parse('https://youtube.com/watch?v=short'),
        isNull,
      );
      expect(
        LocalCastYoutubeUrlParser.parse('https://youtube.com/playlist?list=bad'),
        isNull,
      );
      expect(
        LocalCastYoutubeUrlParser.parse('javascript:alert(1)'),
        isNull,
      );
    });
  });

  group('LocalCastYoutubeSyncController', () {
    test(
        'follows Pomodoro start, pause, default break pause, and next Pomodoro resume',
        () {
      final ctrl = LocalCastYoutubeSyncController()
        ..onSourceLoaded()
        ..playerReady = true
        ..playerState = YoutubePlayerRuntimeState.cued;

      // Idle initially -> no command
      expect(
        ctrl.onTimerSnapshot(
          mode: 'pomodoro',
          pomodoroPhase: 'focus',
          pomodoroStatus: 'idle',
          unboundedRunning: false,
        ),
        YoutubeSyncCommand.none,
      );

      // Pomodoro focus starts -> play
      expect(
        ctrl.onTimerSnapshot(
          mode: 'pomodoro',
          pomodoroPhase: 'focus',
          pomodoroStatus: 'running',
          unboundedRunning: false,
        ),
        YoutubeSyncCommand.play,
      );

      // Repeated 5s watchdog snapshot -> no duplicate command
      expect(
        ctrl.onTimerSnapshot(
          mode: 'pomodoro',
          pomodoroPhase: 'focus',
          pomodoroStatus: 'running',
          unboundedRunning: false,
        ),
        YoutubeSyncCommand.none,
      );

      // Pomodoro paused -> pause & mark pausedByTimer
      expect(
        ctrl.onTimerSnapshot(
          mode: 'pomodoro',
          pomodoroPhase: 'focus',
          pomodoroStatus: 'paused',
          unboundedRunning: false,
        ),
        YoutubeSyncCommand.pause,
      );
      expect(ctrl.pausedByTimer, isTrue);

      // Pomodoro resumes -> play
      expect(
        ctrl.onTimerSnapshot(
          mode: 'pomodoro',
          pomodoroPhase: 'focus',
          pomodoroStatus: 'running',
          unboundedRunning: false,
        ),
        YoutubeSyncCommand.play,
      );

      // Break starts (default continueDuringBreaks == false) -> pause
      expect(
        ctrl.onTimerSnapshot(
          mode: 'pomodoro',
          pomodoroPhase: 'shortBreak',
          pomodoroStatus: 'running',
          unboundedRunning: false,
        ),
        YoutubeSyncCommand.pause,
      );
      expect(ctrl.pausedByTimer, isTrue);

      // Next Pomodoro starts -> auto-resumes because it was paused by timer
      expect(
        ctrl.onTimerSnapshot(
          mode: 'pomodoro',
          pomodoroPhase: 'focus',
          pomodoroStatus: 'running',
          unboundedRunning: false,
        ),
        YoutubeSyncCommand.play,
      );
    });

    test('respects continueDuringBreaks setting and manual user pause', () {
      final ctrl = LocalCastYoutubeSyncController()
        ..onSourceLoaded()
        ..playerReady = true
        ..continueDuringBreaks = true
        ..playerState = YoutubePlayerRuntimeState.cued;

      // Focus starts -> play
      expect(
        ctrl.onTimerSnapshot(
          mode: 'pomodoro',
          pomodoroPhase: 'focus',
          pomodoroStatus: 'running',
          unboundedRunning: false,
        ),
        YoutubeSyncCommand.play,
      );

      // Break starts with continueDuringBreaks == true -> stays playing
      expect(
        ctrl.onTimerSnapshot(
          mode: 'pomodoro',
          pomodoroPhase: 'shortBreak',
          pomodoroStatus: 'running',
          unboundedRunning: false,
        ),
        YoutubeSyncCommand.none,
      );
      expect(ctrl.playerState, YoutubePlayerRuntimeState.playing);

      // Toggling continueDuringBreaks off mid-break -> pauses immediately
      expect(ctrl.setContinueDuringBreaks(false), YoutubeSyncCommand.pause);
      expect(ctrl.pausedByTimer, isTrue);

      // Toggling continueDuringBreaks back on mid-break -> resumes
      expect(ctrl.setContinueDuringBreaks(true), YoutubeSyncCommand.play);

      // User manually pauses YouTube during focus
      ctrl.onTimerSnapshot(
        mode: 'pomodoro',
        pomodoroPhase: 'focus',
        pomodoroStatus: 'running',
        unboundedRunning: false,
      );
      ctrl.onUserManualPause();
      expect(ctrl.manuallyPausedByUser, isTrue);

      // Pause then resume Pomodoro -> must NOT unexpectedly resume YouTube
      expect(
        ctrl.onTimerSnapshot(
          mode: 'pomodoro',
          pomodoroPhase: 'focus',
          pomodoroStatus: 'paused',
          unboundedRunning: false,
        ),
        YoutubeSyncCommand.none,
      );
      expect(
        ctrl.onTimerSnapshot(
          mode: 'pomodoro',
          pomodoroPhase: 'focus',
          pomodoroStatus: 'running',
          unboundedRunning: false,
        ),
        YoutubeSyncCommand.none,
      );
      expect(ctrl.manuallyPausedByUser, isTrue);

      // User manually presses Play -> re-enables automatic sync
      ctrl.onUserManualPlay();
      expect(ctrl.manuallyPausedByUser, isFalse);
      expect(
        ctrl.onTimerSnapshot(
          mode: 'pomodoro',
          pomodoroPhase: 'focus',
          pomodoroStatus: 'paused',
          unboundedRunning: false,
        ),
        YoutubeSyncCommand.pause,
      );
    });
  });

  group('LocalCastServer YouTube assets & headers', () {
    test(
        'serves /youtube.css and /youtube.js with YouTube-compatible Referrer-Policy and CSP',
        () async {
      final server = LocalCastServer(
        htmlBuilder: buildLocalCastWebHtml,
        buildSnapshot: () => const <String, dynamic>{},
        onCommand: (_, _, _) async => null,
        onClientsChanged: () {},
      );
      final port = await server.start(
        preferredPort: 0,
        bindAddress: InternetAddress.loopbackIPv4,
      );
      addTearDown(server.stop);

      final client = HttpClient();
      addTearDown(() => client.close(force: true));

      for (final path in ['/', '/youtube.css', '/youtube.js']) {
        final req = await client.getUrl(Uri.parse('http://127.0.0.1:$port$path'));
        final res = await req.close();
        final body = await utf8.decoder.bind(res).join();

        expect(res.statusCode, HttpStatus.ok);
        expect(
          res.headers.value('referrer-policy'),
          'strict-origin-when-cross-origin',
        );
        final csp = res.headers.value('content-security-policy') ?? '';
        expect(csp, contains('https://www.youtube.com'));
        expect(csp, contains('frame-src'));
        expect(body, isNotEmpty);
      }
    });
  });
}
