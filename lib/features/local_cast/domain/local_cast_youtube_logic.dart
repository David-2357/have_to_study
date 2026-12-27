/// Parsed and validated YouTube source extracted from a user-supplied URL.
class LocalCastYoutubeSource {
  final String? videoId;
  final String? playlistId;
  final int startSeconds;
  final int playlistIndex;
  final String normalizedUrl;

  const LocalCastYoutubeSource({
    this.videoId,
    this.playlistId,
    this.startSeconds = 0,
    this.playlistIndex = 0,
    required this.normalizedUrl,
  });

  bool get isPlaylist => playlistId != null && playlistId!.isNotEmpty;
  bool get hasVideo => videoId != null && videoId!.isNotEmpty;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LocalCastYoutubeSource &&
          videoId == other.videoId &&
          playlistId == other.playlistId &&
          startSeconds == other.startSeconds &&
          playlistIndex == other.playlistIndex &&
          normalizedUrl == other.normalizedUrl;

  @override
  int get hashCode => Object.hash(
        videoId,
        playlistId,
        startSeconds,
        playlistIndex,
        normalizedUrl,
      );
}

/// Validates and normalizes YouTube video and playlist URLs without external
/// dependencies or API keys.
class LocalCastYoutubeUrlParser {
  const LocalCastYoutubeUrlParser._();

  static final RegExp _videoIdRegex = RegExp(r'^[A-Za-z0-9_-]{11}$');
  static final RegExp _playlistIdRegex = RegExp(r'^[A-Za-z0-9_-]{10,64}$');
  static final RegExp _hmsRegex = RegExp(r'^(?:(\d+)h)?(?:(\d+)m)?(?:(\d+)s)?$');

  static const Set<String> _allowedHosts = {
    'youtube.com',
    'www.youtube.com',
    'm.youtube.com',
    'music.youtube.com',
    'youtu.be',
    'www.youtu.be',
    'youtube-nocookie.com',
    'www.youtube-nocookie.com',
  };

  /// Parses a user-pasted YouTube URL into a normalized [LocalCastYoutubeSource],
  /// or returns `null` if the input is not a valid YouTube video/playlist URL.
  static LocalCastYoutubeSource? parse(String rawInput) {
    final trimmed = rawInput.trim();
    if (trimmed.isEmpty) return null;

    final candidate =
        trimmed.startsWith('http://') || trimmed.startsWith('https://')
            ? trimmed
            : 'https://$trimmed';

    final uri = Uri.tryParse(candidate);
    if (uri == null || (uri.scheme != 'http' && uri.scheme != 'https')) {
      return null;
    }

    final host = uri.host.toLowerCase();
    if (!_allowedHosts.contains(host)) {
      return null;
    }

    String? videoId;
    String? playlistId;
    final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
    final query = uri.queryParameters;

    if (host == 'youtu.be' || host == 'www.youtu.be') {
      if (segments.isNotEmpty) {
        videoId = segments.first;
      }
      playlistId = query['list'];
    } else {
      final first = segments.isNotEmpty ? segments.first.toLowerCase() : '';
      if (first == 'watch') {
        videoId = query['v'];
        playlistId = query['list'];
      } else if (first == 'playlist') {
        playlistId = query['list'];
      } else if ((first == 'embed' ||
              first == 'shorts' ||
              first == 'live' ||
              first == 'v') &&
          segments.length >= 2) {
        if (segments[1].toLowerCase() == 'videoseries') {
          playlistId = query['list'];
        } else {
          videoId = segments[1];
          playlistId = query['list'];
        }
      } else {
        // Fallback for bare root URLs with ?v= or ?list=
        videoId = query['v'];
        playlistId = query['list'];
      }
    }

    final validVideo =
        (videoId != null && _videoIdRegex.hasMatch(videoId)) ? videoId : null;
    final validPlaylist =
        (playlistId != null && _playlistIdRegex.hasMatch(playlistId))
            ? playlistId
            : null;

    if (validVideo == null && validPlaylist == null) {
      return null;
    }

    final startSeconds = parseTimestampSeconds(query['t'] ?? query['start']);
    final rawIndex = int.tryParse(query['index'] ?? '');
    final playlistIndex =
        (rawIndex != null && rawIndex > 0) ? (rawIndex - 1) : 0;

    final String normalizedUrl;
    if (validVideo != null && validPlaylist != null) {
      normalizedUrl =
          'https://www.youtube.com/watch?v=$validVideo&list=$validPlaylist';
    } else if (validVideo != null) {
      normalizedUrl = 'https://www.youtube.com/watch?v=$validVideo';
    } else {
      normalizedUrl = 'https://www.youtube.com/playlist?list=$validPlaylist';
    }

    return LocalCastYoutubeSource(
      videoId: validVideo,
      playlistId: validPlaylist,
      startSeconds: startSeconds,
      playlistIndex: playlistIndex,
      normalizedUrl: normalizedUrl,
    );
  }

  /// Parses YouTube `t=` or `start=` parameters (e.g. `90`, `90s`, `1m30s`, `1h2m3s`).
  static int parseTimestampSeconds(String? raw) {
    if (raw == null || raw.trim().isEmpty) return 0;
    final cleaned = raw.trim().toLowerCase();
    final direct = int.tryParse(cleaned);
    if (direct != null) return direct < 0 ? 0 : direct;

    final match = _hmsRegex.firstMatch(cleaned);
    if (match == null) return 0;
    final h = int.tryParse(match.group(1) ?? '') ?? 0;
    final m = int.tryParse(match.group(2) ?? '') ?? 0;
    final s = int.tryParse(match.group(3) ?? '') ?? 0;
    final total = h * 3600 + m * 60 + s;
    return total < 0 ? 0 : total;
  }
}

enum YoutubeSyncCommand { none, play, pause }

enum YoutubePlayerRuntimeState {
  unstarted,
  ended,
  playing,
  paused,
  buffering,
  cued,
}

/// Deterministic Pomodoro-to-YouTube synchronization state machine.
/// Mirrors the exact client-side JavaScript coordinator so every transition
/// (start, pause, break, continueDuringBreaks, manual pause override,
/// duplicate watchdog snapshots, and reconnects) is unit-tested.
class LocalCastYoutubeSyncController {
  bool hasSource = false;
  bool playerReady = false;
  YoutubePlayerRuntimeState playerState = YoutubePlayerRuntimeState.unstarted;
  bool continueDuringBreaks = false;

  bool _pausedByTimer = false;
  bool _manuallyPausedByUser = false;
  String? _lastEffectiveTimerState;

  bool get pausedByTimer => _pausedByTimer;
  bool get manuallyPausedByUser => _manuallyPausedByUser;

  /// Records a manual Play action by the user (either via our controls or
  /// directly inside the YouTube iframe).
  void onUserManualPlay() {
    _manuallyPausedByUser = false;
    _pausedByTimer = false;
    playerState = YoutubePlayerRuntimeState.playing;
  }

  /// Records a manual Pause action by the user (either via our controls or
  /// directly inside the YouTube iframe).
  void onUserManualPause() {
    _manuallyPausedByUser = true;
    _pausedByTimer = false;
    playerState = YoutubePlayerRuntimeState.paused;
  }

  /// Resets per-source sync flags when loading a brand-new video/playlist.
  void onSourceLoaded() {
    hasSource = true;
    _pausedByTimer = false;
    _manuallyPausedByUser = false;
  }

  void onSourceCleared() {
    hasSource = false;
    _pausedByTimer = false;
    _manuallyPausedByUser = false;
    playerState = YoutubePlayerRuntimeState.unstarted;
  }

  /// Evaluates an incoming authoritative LocalCast timer snapshot and returns
  /// the single command (`play`, `pause`, or `none`) to dispatch to the player.
  YoutubeSyncCommand onTimerSnapshot({
    required String mode,
    required String pomodoroPhase,
    required String pomodoroStatus,
    required bool unboundedRunning,
  }) {
    final effectiveState = _classifyTimerState(
      mode: mode,
      pomodoroPhase: pomodoroPhase,
      pomodoroStatus: pomodoroStatus,
      unboundedRunning: unboundedRunning,
    );

    final previousState = _lastEffectiveTimerState;
    _lastEffectiveTimerState = effectiveState;

    // Ignore duplicate snapshots (5s keep-alive watchdog, unchanged reconnects).
    if (previousState == effectiveState) {
      return YoutubeSyncCommand.none;
    }

    if (!hasSource || !playerReady) {
      return YoutubeSyncCommand.none;
    }

    final isPlayingOrBuffering =
        playerState == YoutubePlayerRuntimeState.playing ||
            playerState == YoutubePlayerRuntimeState.buffering;

    if (effectiveState == 'focus_running') {
      if (_manuallyPausedByUser) {
        return YoutubeSyncCommand.none;
      }
      _pausedByTimer = false;
      if (!isPlayingOrBuffering) {
        playerState = YoutubePlayerRuntimeState.playing;
        return YoutubeSyncCommand.play;
      }
      return YoutubeSyncCommand.none;
    }

    if (effectiveState == 'break_running') {
      if (continueDuringBreaks) {
        if (_pausedByTimer && !_manuallyPausedByUser && !isPlayingOrBuffering) {
          _pausedByTimer = false;
          playerState = YoutubePlayerRuntimeState.playing;
          return YoutubeSyncCommand.play;
        }
        return YoutubeSyncCommand.none;
      }
      if (isPlayingOrBuffering) {
        _pausedByTimer = true;
        playerState = YoutubePlayerRuntimeState.paused;
        return YoutubeSyncCommand.pause;
      }
      return YoutubeSyncCommand.none;
    }

    // focus_paused or break_paused
    if (isPlayingOrBuffering) {
      _pausedByTimer = true;
      playerState = YoutubePlayerRuntimeState.paused;
      return YoutubeSyncCommand.pause;
    }
    return YoutubeSyncCommand.none;
  }

  /// Re-evaluates playback immediately when the user toggles
  /// "Continue during breaks" while currently on a running break.
  YoutubeSyncCommand setContinueDuringBreaks(bool value) {
    if (continueDuringBreaks == value) return YoutubeSyncCommand.none;
    continueDuringBreaks = value;
    if (!hasSource || !playerReady) return YoutubeSyncCommand.none;

    final isPlayingOrBuffering =
        playerState == YoutubePlayerRuntimeState.playing ||
            playerState == YoutubePlayerRuntimeState.buffering;

    if (_lastEffectiveTimerState == 'break_running') {
      if (value) {
        if (_pausedByTimer && !_manuallyPausedByUser && !isPlayingOrBuffering) {
          _pausedByTimer = false;
          playerState = YoutubePlayerRuntimeState.playing;
          return YoutubeSyncCommand.play;
        }
      } else {
        if (isPlayingOrBuffering) {
          _pausedByTimer = true;
          playerState = YoutubePlayerRuntimeState.paused;
          return YoutubeSyncCommand.pause;
        }
      }
    }
    return YoutubeSyncCommand.none;
  }

  static String _classifyTimerState({
    required String mode,
    required String pomodoroPhase,
    required String pomodoroStatus,
    required bool unboundedRunning,
  }) {
    if (mode == 'unbounded') {
      return unboundedRunning ? 'focus_running' : 'focus_paused';
    }
    final isBreak =
        pomodoroPhase == 'shortBreak' || pomodoroPhase == 'longBreak';
    if (isBreak) {
      return pomodoroStatus == 'running' ? 'break_running' : 'break_paused';
    }
    return pomodoroStatus == 'running' ? 'focus_running' : 'focus_paused';
  }
}
