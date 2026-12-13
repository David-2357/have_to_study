import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;

class AudioFeedbackService {
  static const String customSoundPrefix = 'custom:';
  static const Duration maxCustomSoundDuration = Duration(seconds: 30);
  static const Duration customSoundTrimThreshold = Duration(seconds: 10);

  static final AudioFeedbackService _instance = AudioFeedbackService._internal();
  factory AudioFeedbackService() => _instance;
  AudioFeedbackService._internal();

  AudioPlayer? _player;
  StreamSubscription<void>? _completeSub;
  StreamSubscription<PlayerState>? _stateSub;
  Timer? _customStopTimer;
  int _playGeneration = 0;
  bool _mutedByLocalCast = false;
  final ValueNotifier<String?> activeSoundNotifier = ValueNotifier<String?>(null);
  static final Map<String, Uint8List> _wavCache = {};

  bool get isMutedByLocalCast => _mutedByLocalCast;

  void setMutedByLocalCast(bool muted) {
    _mutedByLocalCast = muted;
    if (muted) {
      unawaited(stop());
    }
  }

  static bool isCustomSound(String sound) => sound.startsWith(customSoundPrefix);

  static final RegExp _segmentSuffixRegex =
      RegExp(r'#start=(\d+)&end=(\d+)$');

  static ({String path, int? startMs, int? endMs})? parseCustomSound(
    String sound,
  ) {
    if (!isCustomSound(sound)) return null;
    final raw = sound.substring(customSoundPrefix.length).trim();
    if (raw.isEmpty) return null;
    final match = _segmentSuffixRegex.firstMatch(raw);
    if (match != null) {
      final path = raw.substring(0, match.start).trim();
      if (path.isEmpty) return null;
      final startMs = int.tryParse(match.group(1)!);
      final endMs = int.tryParse(match.group(2)!);
      return (path: path, startMs: startMs, endMs: endMs);
    }
    return (path: raw, startMs: null, endMs: null);
  }

  static String encodeCustomSound(
    String path, {
    int? startMs,
    int? endMs,
  }) {
    if (startMs != null && endMs != null && endMs > startMs) {
      return '$customSoundPrefix$path#start=$startMs&end=$endMs';
    }
    return '$customSoundPrefix$path';
  }

  static String? customFilePath(String sound) => parseCustomSound(sound)?.path;

  static String customFileName(String sound) {
    final path = customFilePath(sound);
    if (path == null) return '';
    return p.basename(path);
  }

  Future<Duration?> getAudioDuration(String filePath) async {
    final probe = AudioPlayer();
    try {
      await probe.setSource(DeviceFileSource(filePath));
      return await probe.getDuration().timeout(
        const Duration(seconds: 4),
        onTimeout: () => null,
      );
    } catch (_) {
      return null;
    } finally {
      try {
        await probe.dispose();
      } catch (_) {}
    }
  }

  AudioPlayer get player {
    if (_player == null) {
      _player = AudioPlayer();
      _completeSub = _player!.onPlayerComplete.listen((_) {
        _customStopTimer?.cancel();
        _customStopTimer = null;
        activeSoundNotifier.value = null;
      });
      _stateSub = _player!.onPlayerStateChanged.listen((state) {
        if (state == PlayerState.completed) {
          _customStopTimer?.cancel();
          _customStopTimer = null;
          activeSoundNotifier.value = null;
        }
      });
      try {
        _player!.setAudioContext(
          AudioContext(
            android: const AudioContextAndroid(
              isSpeakerphoneOn: true,
              stayAwake: true,
              contentType: AndroidContentType.sonification,
              usageType: AndroidUsageType.alarm,
              audioFocus: AndroidAudioFocus.gainTransientMayDuck,
            ),
            iOS: AudioContextIOS(
              category: AVAudioSessionCategory.playback,
              options: const {
                AVAudioSessionOptions.duckOthers,
              },
            ),
          ),
        );
      } catch (_) {}
    }
    return _player!;
  }

  Uint8List _generateSequenceWav({
    required double totalDurationSec,
    required List<({
      double startSec,
      double durationSec,
      List<double> freqs,
      List<double> weights,
      double decayFactor,
    })> notes,
  }) {
    const sampleRate = 22050;
    final clampedDuration = totalDurationSec.clamp(0.5, 10.0);
    final totalSamples = (sampleRate * clampedDuration).toInt();
    final byteCount = totalSamples * 2;
    final buffer = ByteData(44 + byteCount);

    // RIFF header
    buffer.setUint8(0, 0x52); // R
    buffer.setUint8(1, 0x49); // I
    buffer.setUint8(2, 0x46); // F
    buffer.setUint8(3, 0x46); // F
    buffer.setUint32(4, 36 + byteCount, Endian.little);
    buffer.setUint8(8, 0x57); // W
    buffer.setUint8(9, 0x41); // A
    buffer.setUint8(10, 0x56); // V
    buffer.setUint8(11, 0x45); // E

    // fmt chunk
    buffer.setUint8(12, 0x66); // f
    buffer.setUint8(13, 0x6D); // m
    buffer.setUint8(14, 0x74); // t
    buffer.setUint8(15, 0x20); // ' '
    buffer.setUint32(16, 16, Endian.little);
    buffer.setUint16(20, 1, Endian.little); // PCM
    buffer.setUint16(22, 1, Endian.little); // Mono
    buffer.setUint32(24, sampleRate, Endian.little);
    buffer.setUint32(28, sampleRate * 2, Endian.little);
    buffer.setUint16(32, 2, Endian.little);
    buffer.setUint16(34, 16, Endian.little);

    // data chunk
    buffer.setUint8(36, 0x64); // d
    buffer.setUint8(37, 0x61); // a
    buffer.setUint8(38, 0x74); // t
    buffer.setUint8(39, 0x61); // a
    buffer.setUint32(40, byteCount, Endian.little);

    final mix = Float64List(totalSamples);
    for (final note in notes) {
      final startSample = (note.startSec * sampleRate).round().clamp(0, totalSamples);
      final noteSamples = (note.durationSec * sampleRate).round();
      final endSample = (startSample + noteSamples).clamp(0, totalSamples);
      for (int i = startSample; i < endSample; i++) {
        final localT = (i - startSample) / sampleRate;
        // Soft 8ms attack prevents clicks while keeping crisp bell transients.
        final attack = localT < 0.008 ? (localT / 0.008) : 1.0;
        final envelope = attack * math.exp(-note.decayFactor * localT);
        double sample = 0;
        for (int f = 0; f < note.freqs.length; f++) {
          sample += math.sin(2 * math.pi * note.freqs[f] * localT) *
              note.weights[f];
        }
        mix[i] += sample * envelope;
      }
    }

    var offset = 44;
    for (int i = 0; i < totalSamples; i++) {
      final value = (mix[i] * 26000).clamp(-32767.0, 32767.0).toInt();
      buffer.setInt16(offset, value, Endian.little);
      offset += 2;
    }

    return buffer.buffer.asUint8List();
  }

  // Reproducir sonido al completar fase de pomodoro
  Future<void> playCompletionAlert(String soundType) async {
    if (_mutedByLocalCast) return;
    try {
      HapticFeedback.mediumImpact();
      await playTone(soundType);
    } catch (_) {
      if (_mutedByLocalCast) return;
      try {
        await SystemSound.play(SystemSoundType.alert);
      } catch (_) {}
    }
  }

  // Reproducir tono para previsualización o alerta
  Future<void> playTone(String soundType, {String? sourceId}) async {
    if (_mutedByLocalCast) return;
    try {
      final gen = ++_playGeneration;
      _customStopTimer?.cancel();
      _customStopTimer = null;

      final customSpec = parseCustomSound(soundType);
      if (customSpec != null && File(customSpec.path).existsSync()) {
        final startMs = (customSpec.startMs ?? 0).clamp(0, 1 << 30);
        final endMs = customSpec.endMs;
        final playDuration = (endMs != null && endMs > startMs)
            ? Duration(
                milliseconds: (endMs - startMs).clamp(
                  500,
                  maxCustomSoundDuration.inMilliseconds,
                ),
              )
            : maxCustomSoundDuration;
        await player.stop();
        if (gen != _playGeneration) return;
        activeSoundNotifier.value = sourceId ?? soundType;
        await player.play(
          DeviceFileSource(customSpec.path),
          position: Duration(milliseconds: startMs),
        );
        _customStopTimer = Timer(playDuration, () {
          if (gen == _playGeneration) {
            stop();
          }
        });
        return;
      }

      final soundLower = soundType.toLowerCase();
      final double toneDurationSec;
      if (soundLower.contains('cuenco')) {
        toneDurationSec = 9.0;
      } else if (soundLower.contains('zen') || isCustomSound(soundType)) {
        toneDurationSec = 8.0;
      } else {
        toneDurationSec = 7.5;
      }
      final cacheKey = 'v3:$soundLower';
      Uint8List? bytes = _wavCache[cacheKey];

      if (bytes == null) {
        if (soundLower.contains('cuenco')) {
          // Cuenco tibetano: dynamic resonant multi-pitch singing-bowl sequence (9.0s)
          bytes = _generateSequenceWav(
            totalDurationSec: toneDurationSec,
            notes: [
              (
                startSec: 0.0,
                durationSec: 2.2,
                freqs: [392.0, 395.0, 784.0, 1176.0],
                weights: [0.55, 0.3, 0.35, 0.2],
                decayFactor: 1.5,
              ),
              (
                startSec: 0.75,
                durationSec: 2.2,
                freqs: [440.0, 443.0, 880.0, 1320.0],
                weights: [0.55, 0.3, 0.35, 0.2],
                decayFactor: 1.5,
              ),
              (
                startSec: 1.5,
                durationSec: 3.0,
                freqs: [587.33, 591.0, 1174.66, 1762.0],
                weights: [0.6, 0.3, 0.35, 0.2],
                decayFactor: 1.15,
              ),
              (
                startSec: 4.4,
                durationSec: 2.0,
                freqs: [493.88, 987.77, 1481.65],
                weights: [0.6, 0.35, 0.2],
                decayFactor: 1.5,
              ),
              (
                startSec: 5.1,
                durationSec: 3.9,
                freqs: [783.99, 788.0, 1174.66, 1567.98],
                weights: [0.6, 0.3, 0.35, 0.25],
                decayFactor: 0.95,
              ),
            ],
          );
        } else if (soundLower.contains('zen') || isCustomSound(soundType)) {
          // Campana zen: 4 bright temple-bell chimes (8.0s)
          bytes = _generateSequenceWav(
            totalDurationSec: toneDurationSec,
            notes: [
              for (final start in [0.0, 2.0, 4.0, 6.0])
                (
                  startSec: start,
                  durationSec: 2.0,
                  freqs: [587.33, 1174.66, 1762.0],
                  weights: [0.65, 0.25, 0.1],
                  decayFactor: 1.9,
                ),
            ],
          );
        } else {
          // Tono suave: warm ascending chime arpeggio repeated twice (7.5s)
          bytes = _generateSequenceWav(
            totalDurationSec: toneDurationSec,
            notes: [
              for (final cycleStart in [0.0, 3.6]) ...[
                (
                  startSec: cycleStart,
                  durationSec: 1.5,
                  freqs: [523.25, 1046.5],
                  weights: [0.78, 0.22],
                  decayFactor: 2.2,
                ),
                (
                  startSec: cycleStart + 0.45,
                  durationSec: 1.5,
                  freqs: [659.25, 1318.5],
                  weights: [0.78, 0.22],
                  decayFactor: 2.2,
                ),
                (
                  startSec: cycleStart + 0.9,
                  durationSec: 2.4,
                  freqs: [783.99, 1046.5, 1567.98],
                  weights: [0.55, 0.3, 0.15],
                  decayFactor: 1.6,
                ),
              ],
            ],
          );
        }
        _wavCache[cacheKey] = bytes;
      }

      await player.stop();
      if (gen != _playGeneration) return;
      activeSoundNotifier.value = sourceId ?? soundType;
      await player.play(BytesSource(bytes));
      _customStopTimer = Timer(
        Duration(milliseconds: (toneDurationSec * 1000).round() + 250),
        () {
          if (gen == _playGeneration) {
            stop();
          }
        },
      );
    } catch (_) {
      activeSoundNotifier.value = null;
      try {
        await SystemSound.play(SystemSoundType.alert);
      } catch (_) {}
    }
  }

  Future<void> stop() async {
    _playGeneration++;
    _customStopTimer?.cancel();
    _customStopTimer = null;
    activeSoundNotifier.value = null;
    try {
      await _player?.stop();
    } catch (_) {}
  }

  void dispose() {
    _playGeneration++;
    _customStopTimer?.cancel();
    _customStopTimer = null;
    _completeSub?.cancel();
    _completeSub = null;
    _stateSub?.cancel();
    _stateSub = null;
    activeSoundNotifier.value = null;
    _player?.dispose();
    _player = null;
  }
}
