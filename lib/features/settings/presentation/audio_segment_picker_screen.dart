import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/services/audio_feedback_service.dart';
import '../../../core/theme/app_color_theme.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/app_chip.dart';
import '../../../shared/widgets/responsive_content.dart';

class AudioSegmentPickerScreen extends StatefulWidget {
  final String filePath;
  final String fileName;
  final Duration totalDuration;
  final int? initialStartMs;
  final int? initialEndMs;

  const AudioSegmentPickerScreen({
    super.key,
    required this.filePath,
    required this.fileName,
    required this.totalDuration,
    this.initialStartMs,
    this.initialEndMs,
  });

  @override
  State<AudioSegmentPickerScreen> createState() =>
      _AudioSegmentPickerScreenState();
}

class _AudioSegmentPickerScreenState extends State<AudioSegmentPickerScreen> {
  static const int _minSegmentMs = 1000;
  static const int _maxSegmentMs = 30000;

  late final AudioPlayer _player;
  StreamSubscription<Duration>? _posSub;
  StreamSubscription<void>? _completeSub;

  late int _totalMs;
  late int _startMs;
  late int _endMs;
  int _currentPosMs = 0;
  bool _isPlaying = false;
  final bool _loopSegment = true;
  bool _isHandlingBoundary = false;

  AppColorTheme get colors => context.colors;

  @override
  void initState() {
    super.initState();
    AudioFeedbackService().stop();

    _totalMs = widget.totalDuration.inMilliseconds.clamp(_minSegmentMs, 1 << 30);
    final initStart = (widget.initialStartMs ?? 0).clamp(0, _totalMs - _minSegmentMs);
    final defaultEnd = (initStart + _maxSegmentMs).clamp(initStart + _minSegmentMs, _totalMs);
    _startMs = initStart;
    _endMs = (widget.initialEndMs ?? defaultEnd)
        .clamp(initStart + _minSegmentMs, initStart + _maxSegmentMs)
        .clamp(initStart + _minSegmentMs, _totalMs);
    _currentPosMs = _startMs;

    _player = AudioPlayer();
    _initPlayer();
  }

  Future<void> _initPlayer() async {
    try {
      await _player.setAudioContext(
        AudioContext(
          android: const AudioContextAndroid(
            isSpeakerphoneOn: true,
            stayAwake: true,
            contentType: AndroidContentType.music,
            usageType: AndroidUsageType.media,
          ),
        ),
      );
      await _player.setSource(DeviceFileSource(widget.filePath));
    } catch (_) {}

    _posSub = _player.onPositionChanged.listen((pos) {
      if (!mounted) return;
      final ms = pos.inMilliseconds;
      setState(() => _currentPosMs = ms);
      if (_isPlaying && ms >= _endMs && !_isHandlingBoundary) {
        _handleSegmentEnd();
      }
    });

    _completeSub = _player.onPlayerComplete.listen((_) {
      if (!mounted) return;
      if (_isPlaying && !_isHandlingBoundary) {
        _handleSegmentEnd();
      }
    });
  }

  Future<void> _handleSegmentEnd() async {
    _isHandlingBoundary = true;
    try {
      if (_loopSegment) {
        await _player.seek(Duration(milliseconds: _startMs));
        await _player.resume();
        if (mounted) {
          setState(() => _currentPosMs = _startMs);
        }
      } else {
        await _player.pause();
        await _player.seek(Duration(milliseconds: _startMs));
        if (mounted) {
          setState(() {
            _isPlaying = false;
            _currentPosMs = _startMs;
          });
        }
      }
    } catch (_) {
    } finally {
      _isHandlingBoundary = false;
    }
  }

  Future<void> _restartSegment() async {
    HapticFeedback.lightImpact();
    try {
      await _player.play(
        DeviceFileSource(widget.filePath),
        position: Duration(milliseconds: _startMs),
      );
      if (mounted) {
        setState(() {
          _isPlaying = true;
          _currentPosMs = _startMs;
        });
      }
    } catch (_) {}
  }

  Future<void> _togglePlayPause() async {
    HapticFeedback.lightImpact();
    try {
      if (_isPlaying) {
        await _player.pause();
        if (mounted) setState(() => _isPlaying = false);
      } else {
        final target = (_currentPosMs < _startMs || _currentPosMs >= _endMs)
            ? _startMs
            : _currentPosMs;
        await _player.play(
          DeviceFileSource(widget.filePath),
          position: Duration(milliseconds: target),
        );
        if (mounted) {
          setState(() {
            _isPlaying = true;
            _currentPosMs = target;
          });
        }
      }
    } catch (_) {}
  }

  void _updateRange(RangeValues values) {
    int newStart = values.start.round().clamp(0, _totalMs - _minSegmentMs);
    int newEnd = values.end.round().clamp(_minSegmentMs, _totalMs);

    final startMoved = (newStart - _startMs).abs() >= (newEnd - _endMs).abs();

    if (startMoved) {
      if (newEnd - newStart < _minSegmentMs) {
        newEnd = (newStart + _minSegmentMs).clamp(_minSegmentMs, _totalMs);
        if (newEnd - newStart < _minSegmentMs) {
          newStart = (newEnd - _minSegmentMs).clamp(0, _totalMs);
        }
      } else if (newEnd - newStart > _maxSegmentMs) {
        newEnd = (newStart + _maxSegmentMs).clamp(_minSegmentMs, _totalMs);
      }
    } else {
      if (newEnd - newStart < _minSegmentMs) {
        newStart = (newEnd - _minSegmentMs).clamp(0, _totalMs);
        if (newEnd - newStart < _minSegmentMs) {
          newEnd = (newStart + _minSegmentMs).clamp(_minSegmentMs, _totalMs);
        }
      } else if (newEnd - newStart > _maxSegmentMs) {
        newStart = (newEnd - _maxSegmentMs).clamp(0, _totalMs);
      }
    }

    setState(() {
      _startMs = newStart;
      _endMs = newEnd;
      if (_currentPosMs < _startMs || _currentPosMs >= _endMs) {
        _currentPosMs = _startMs;
      }
    });
  }

  Future<void> _syncPlaybackToRange() async {
    if (!_isPlaying) return;
    try {
      final pos = await _player.getCurrentPosition();
      final ms = pos?.inMilliseconds ?? _currentPosMs;
      if (ms < _startMs || ms >= _endMs) {
        await _player.seek(Duration(milliseconds: _startMs));
      }
    } catch (_) {}
  }

  void _nudgeStart(int deltaMs) {
    HapticFeedback.selectionClick();
    final target = (_startMs + deltaMs).clamp(0, _totalMs - _minSegmentMs);
    _updateRange(RangeValues(target.toDouble(), _endMs.toDouble()));
    _syncPlaybackToRange();
  }

  void _nudgeEnd(int deltaMs) {
    HapticFeedback.selectionClick();
    final target = (_endMs + deltaMs).clamp(_minSegmentMs, _totalMs);
    _updateRange(RangeValues(_startMs.toDouble(), target.toDouble()));
    _syncPlaybackToRange();
  }

  String _formatMs(int ms) {
    final totalSeconds = (ms / 1000).round();
    final mins = totalSeconds ~/ 60;
    final secs = totalSeconds % 60;
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _posSub?.cancel();
    _completeSub?.cancel();
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final accent = AppColors.primaryAdaptive(colors.isDark);
    final segmentSeconds = ((_endMs - _startMs) / 1000).round().clamp(1, 30);
    final segmentProgress = (_endMs > _startMs)
        ? ((_currentPosMs - _startMs) / (_endMs - _startMs)).clamp(0.0, 1.0)
        : 0.0;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        backgroundColor: colors.background,
        elevation: 0,
        title: Text(
          l10n.settingsAudioTrimTitle,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: colors.textPrimary,
          ),
        ),
      ),
      body: SafeArea(
        child: ResponsiveContent(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: colors.border),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: colors.isDark
                              ? AppColors.primary.withValues(alpha: 0.22)
                              : AppColors.primaryLight,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.music_note_rounded,
                          color: accent,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.fileName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                                color: colors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              l10n.settingsAudioTrimSubtitle(
                                widget.fileName,
                                _formatMs(_totalMs),
                              ),
                              style: TextStyle(
                                fontSize: 12,
                                color: colors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: colors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          AppChip(
                            label: l10n.settingsAudioTrimDuration(segmentSeconds),
                            variant: AppChipVariant.primary,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          Text(
                            '${_formatMs(_startMs)} – ${_formatMs(_endMs)}',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: colors.textPrimary,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      RangeSlider(
                        values: RangeValues(
                          _startMs.toDouble(),
                          _endMs.toDouble(),
                        ),
                        min: 0,
                        max: _totalMs.toDouble(),
                        activeColor: accent,
                        inactiveColor: colors.surfaceVariant,
                        onChanged: _updateRange,
                        onChangeEnd: (_) => _syncPlaybackToRange(),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '00:00',
                            style: TextStyle(
                              fontSize: 11,
                              color: colors.textMuted,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                          Text(
                            _formatMs(_totalMs),
                            style: TextStyle(
                              fontSize: 11,
                              color: colors.textMuted,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: _buildNudgeBox(
                              label: l10n.settingsAudioTrimStart,
                              value: _formatMs(_startMs),
                              onMinus: _startMs > 0
                                  ? () => _nudgeStart(-1000)
                                  : null,
                              onPlus: _startMs + _minSegmentMs < _totalMs
                                  ? () => _nudgeStart(1000)
                                  : null,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildNudgeBox(
                              label: l10n.settingsAudioTrimEnd,
                              value: _formatMs(_endMs),
                              onMinus: _endMs > _minSegmentMs
                                  ? () => _nudgeEnd(-1000)
                                  : null,
                              onPlus: _endMs < _totalMs
                                  ? () => _nudgeEnd(1000)
                                  : null,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: colors.border),
                  ),
                  child: Column(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: segmentProgress,
                          minHeight: 5,
                          backgroundColor: colors.surfaceVariant,
                          valueColor: AlwaysStoppedAnimation<Color>(accent),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: _togglePlayPause,
                              icon: Icon(
                                _isPlaying
                                    ? Icons.pause_rounded
                                    : Icons.play_arrow_rounded,
                                size: 20,
                              ),
                              label: Text(
                                _isPlaying
                                    ? l10n.settingsAudioTrimPause
                                    : l10n.settingsAudioTrimPlay,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              style: ElevatedButton.styleFrom(
                                minimumSize: const Size(0, 48),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _restartSegment,
                              icon: Icon(
                                Icons.replay_rounded,
                                size: 18,
                                color: colors.textPrimary,
                              ),
                              label: Text(
                                l10n.settingsAudioTrimLoop,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(0, 48),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 12,
                                ),
                                backgroundColor: colors.surfaceVariant
                                    .withValues(alpha: 0.5),
                                foregroundColor: colors.textPrimary,
                                side: BorderSide(color: colors.border),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                textStyle: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(
                        context,
                        (startMs: _startMs, endMs: _endMs),
                      );
                    },
                    icon: const Icon(Icons.check_rounded, size: 20),
                    label: Text(l10n.settingsAudioTrimSave),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(0, 50),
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

  Widget _buildNudgeBox({
    required String label,
    required String value,
    required VoidCallback? onMinus,
    required VoidCallback? onPlus,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: colors.surfaceVariant.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                visualDensity: VisualDensity.compact,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                padding: EdgeInsets.zero,
                onPressed: onMinus,
                icon: const Icon(Icons.remove_rounded, size: 18),
              ),
              Text(
                value,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: colors.textPrimary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                padding: EdgeInsets.zero,
                onPressed: onPlus,
                icon: const Icon(Icons.add_rounded, size: 18),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
