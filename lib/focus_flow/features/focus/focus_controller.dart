import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../models/focus_models.dart';
import '../../services/focus_storage_service.dart';
import '../../services/notification_service.dart';

class FocusController extends ChangeNotifier {
  final FocusStorageService storage;
  final NotificationService notifications;

  Timer? _ticker;
  FocusMode _mode = FocusMode.pomodoro;
  TimerPhase _phase = TimerPhase.idle;
  DateTime? _startedAt;
  int _remainingSeconds = 25 * 60;
  int _totalSeconds = 25 * 60;

  FocusController({
    required this.storage,
    required this.notifications,
  }) {
    _resetDurations();
    storage.addListener(_handleSettingsChanged);
  }

  FocusMode get mode => _mode;
  TimerPhase get phase => _phase;
  int get remainingSeconds => _remainingSeconds;
  int get totalSeconds => _totalSeconds;
  double get progress =>
      _totalSeconds == 0 ? 0 : 1 - (_remainingSeconds / _totalSeconds);
  bool get isRunning => _phase == TimerPhase.running;
  bool get isPaused => _phase == TimerPhase.paused;

  void setMode(FocusMode mode) {
    if (_phase == TimerPhase.running) return;
    _mode = mode;
    _resetDurations();
    notifyListeners();
  }

  void start() {
    if (_phase == TimerPhase.running) return;
    _startedAt ??= DateTime.now();
    _phase = TimerPhase.running;
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    notifyListeners();
  }

  void pause() {
    if (_phase != TimerPhase.running) return;
    _phase = TimerPhase.paused;
    _ticker?.cancel();
    notifyListeners();
  }

  void reset() {
    _ticker?.cancel();
    _startedAt = null;
    _phase = TimerPhase.idle;
    _resetDurations();
    notifyListeners();
  }

  Future<void> _tick() async {
    if (_remainingSeconds <= 1) {
      await _completeSession();
      return;
    }
    _remainingSeconds--;
    notifyListeners();
  }

  Future<void> _completeSession() async {
    _ticker?.cancel();
    final now = DateTime.now();
    final plannedMinutes = storage.settings.minutesFor(_mode);
    final focusedSeconds = _totalSeconds;

    await storage.addSession(
      FocusSession(
        id: now.microsecondsSinceEpoch.toString(),
        startedAt: _startedAt ?? now.subtract(Duration(seconds: focusedSeconds)),
        completedAt: now,
        plannedMinutes: plannedMinutes,
        focusedSeconds: focusedSeconds,
        mode: _mode,
      ),
    );
    await notifications.notifySessionComplete(_mode);

    _phase = TimerPhase.idle;
    _startedAt = null;
    _mode = _mode == FocusMode.pomodoro
        ? FocusMode.shortBreak
        : FocusMode.pomodoro;
    _resetDurations();
    notifyListeners();
  }

  void _handleSettingsChanged() {
    if (_phase == TimerPhase.idle) {
      _resetDurations();
      notifyListeners();
    }
  }

  void _resetDurations() {
    _totalSeconds = storage.settings.minutesFor(_mode) * 60;
    _remainingSeconds = _totalSeconds;
  }

  @override
  void dispose() {
    storage.removeListener(_handleSettingsChanged);
    _ticker?.cancel();
    super.dispose();
  }
}
