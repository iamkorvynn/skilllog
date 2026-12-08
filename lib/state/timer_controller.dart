import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/utils/duration_formatter.dart';

enum TimerStatus { idle, running, paused }

/// Wall-clock-safe stopwatch controller that preserves elapsed time across
/// pause/resume and widget rebuilds.
class TimerController extends ChangeNotifier {
  TimerController({DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;
  Timer? _ticker;

  int? _skillId;
  TimerStatus _status = TimerStatus.idle;
  Duration _accumulatedBeforeRun = Duration.zero;
  DateTime? _runStartedAt;

  int? get skillId => _skillId;
  TimerStatus get status => _status;
  bool get isIdle => _status == TimerStatus.idle;
  bool get isRunning => _status == TimerStatus.running;
  bool get isPaused => _status == TimerStatus.paused;

  Duration get elapsed {
    if (_status == TimerStatus.running && _runStartedAt != null) {
      final delta = _clock().difference(_runStartedAt!);
      if (delta.isNegative) {
        return _accumulatedBeforeRun;
      }
      return _accumulatedBeforeRun + delta;
    }
    return _accumulatedBeforeRun;
  }

  int get roundedSaveMinutes => DurationFormatter.roundElapsedMinutes(elapsed);

  bool get hasElapsedTime => elapsed > Duration.zero;

  void selectSkill(int? skillId) {
    if (_skillId == skillId) return;
    _skillId = skillId;
    notifyListeners();
  }

  void start({int? skillId}) {
    if (skillId != null) {
      _skillId = skillId;
    }
    if (_status == TimerStatus.running) return;
    _runStartedAt = _clock();
    _status = TimerStatus.running;
    _startTicker();
    notifyListeners();
  }

  void pause() {
    if (_status != TimerStatus.running) return;
    if (_runStartedAt != null) {
      final delta = _clock().difference(_runStartedAt!);
      if (!delta.isNegative) {
        _accumulatedBeforeRun += delta;
      }
    }
    _runStartedAt = null;
    _status = TimerStatus.paused;
    _stopTicker();
    notifyListeners();
  }

  void resume() {
    if (_status != TimerStatus.paused) return;
    _runStartedAt = _clock();
    _status = TimerStatus.running;
    _startTicker();
    notifyListeners();
  }

  /// Freezes elapsed time without clearing it so the user can save the session.
  int stopAndGetMinutes() {
    if (_status == TimerStatus.running) {
      pause();
    }
    return roundedSaveMinutes;
  }

  void reset() {
    _stopTicker();
    _accumulatedBeforeRun = Duration.zero;
    _runStartedAt = null;
    _status = TimerStatus.idle;
    notifyListeners();
  }

  void _startTicker() {
    _stopTicker();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      notifyListeners();
    });
  }

  void _stopTicker() {
    _ticker?.cancel();
    _ticker = null;
  }

  @override
  void dispose() {
    _stopTicker();
    super.dispose();
  }
}
