import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/focus_models.dart';

class FocusStorageService extends ChangeNotifier {
  final SharedPreferences _prefs;

  FocusSettings _settings = FocusSettings.defaults();
  List<FocusSession> _sessions = [];
  bool _isPremium = false;
  int _currentStreak = 0;
  int _bestStreak = 0;
  String _lastGoalAwardedDay = '';
  String _selectedMusic = 'Rain';

  FocusStorageService(this._prefs);

  static const _settingsKey = 'focus_flow_settings';
  static const _sessionsKey = 'focus_flow_sessions';
  static const _premiumKey = 'focus_flow_premium_cache';
  static const _currentStreakKey = 'focus_flow_current_streak';
  static const _bestStreakKey = 'focus_flow_best_streak';
  static const _lastGoalAwardedDayKey = 'focus_flow_last_goal_awarded_day';
  static const _selectedMusicKey = 'focus_flow_selected_music';

  FocusSettings get settings => _settings;
  List<FocusSession> get sessions => List.unmodifiable(_sessions);
  bool get isPremium => _isPremium;
  int get currentStreak => _currentStreak;
  int get bestStreak => _bestStreak;
  String get selectedMusic => _selectedMusic;

  Future<void> bootstrap() async {
    final settingsJson = _prefs.getString(_settingsKey);
    if (settingsJson != null) {
      _settings = FocusSettings.fromJson(jsonDecode(settingsJson));
    }

    final sessionsJson = _prefs.getString(_sessionsKey);
    if (sessionsJson != null) {
      final items = jsonDecode(sessionsJson) as List<dynamic>;
      _sessions = items
          .map((item) => FocusSession.fromJson(item as Map<String, dynamic>))
          .toList();
    }

    _isPremium = _prefs.getBool(_premiumKey) ?? false;
    _currentStreak = _prefs.getInt(_currentStreakKey) ?? 0;
    _bestStreak = _prefs.getInt(_bestStreakKey) ?? 0;
    _lastGoalAwardedDay = _prefs.getString(_lastGoalAwardedDayKey) ?? '';
    _selectedMusic = _prefs.getString(_selectedMusicKey) ?? 'Rain';
    await _syncStreakForToday();
  }

  Future<void> updateSettings(FocusSettings settings) async {
    _settings = settings;
    await _prefs.setString(_settingsKey, jsonEncode(settings.toJson()));
    notifyListeners();
  }

  Future<void> addSession(FocusSession session) async {
    _sessions = [session, ..._sessions].take(730).toList();
    await _prefs.setString(
      _sessionsKey,
      jsonEncode(_sessions.map((session) => session.toJson()).toList()),
    );
    await _syncStreakForToday();
    notifyListeners();
  }

  Future<void> setPremiumCache(bool value) async {
    _isPremium = value;
    await _prefs.setBool(_premiumKey, value);
    notifyListeners();
  }

  Future<void> setSelectedMusic(String title) async {
    _selectedMusic = title;
    await _prefs.setString(_selectedMusicKey, title);
    notifyListeners();
  }

  int completedPomodorosFor(DateTime day) {
    return _sessions
        .where((session) =>
            session.mode == FocusMode.pomodoro &&
            _isSameDay(session.completedAt, day))
        .length;
  }

  int focusSecondsFor(DateTime day) {
    return _sessions
        .where((session) =>
            session.mode == FocusMode.pomodoro &&
            _isSameDay(session.completedAt, day))
        .fold<int>(0, (total, session) => total + session.focusedSeconds);
  }

  List<DailyFocusSummary> summaries({int days = 30}) {
    final now = DateTime.now();
    return List.generate(days, (index) {
      final day = DateTime(now.year, now.month, now.day)
          .subtract(Duration(days: index));
      return DailyFocusSummary(
        day: day,
        focusSeconds: focusSecondsFor(day),
        completedSessions: completedPomodorosFor(day),
        goal: _settings.dailyGoal,
      );
    });
  }

  int get totalFocusSeconds => _sessions
      .where((session) => session.mode == FocusMode.pomodoro)
      .fold<int>(0, (total, session) => total + session.focusedSeconds);

  int get completedSessions => _sessions
      .where((session) => session.mode == FocusMode.pomodoro)
      .length;

  int get longestFocusSeconds {
    final pomodoros = _sessions.where((session) => session.mode == FocusMode.pomodoro);
    if (pomodoros.isEmpty) return 0;
    return pomodoros
        .map((session) => session.focusedSeconds)
        .reduce((a, b) => a > b ? a : b);
  }

  double get averageFocusSeconds {
    if (completedSessions == 0) return 0;
    return totalFocusSeconds / completedSessions;
  }

  double get completionRate {
    final days = summaries(days: 7);
    if (days.isEmpty) return 0;
    return days.fold<double>(0, (total, day) => total + day.completionRate) /
        days.length;
  }

  Future<void> _syncStreakForToday() async {
    final today = DateTime.now();
    final todayKey = _dayKey(today);
    final yesterday = today.subtract(const Duration(days: 1));
    final completedToday = completedPomodorosFor(today) >= _settings.dailyGoal;
    final completedYesterday =
        completedPomodorosFor(yesterday) >= _settings.dailyGoal;

    if (completedToday && _lastGoalAwardedDay != todayKey) {
      _currentStreak = completedYesterday ? _currentStreak + 1 : 1;
      _bestStreak = _currentStreak > _bestStreak ? _currentStreak : _bestStreak;
      _lastGoalAwardedDay = todayKey;
      await _persistStreaks();
      return;
    }

    if (!completedToday &&
        _lastGoalAwardedDay.isNotEmpty &&
        _lastGoalAwardedDay != _dayKey(yesterday)) {
      _currentStreak = 0;
      await _persistStreaks();
    }
  }

  Future<void> _persistStreaks() async {
    await _prefs.setInt(_currentStreakKey, _currentStreak);
    await _prefs.setInt(_bestStreakKey, _bestStreak);
    await _prefs.setString(_lastGoalAwardedDayKey, _lastGoalAwardedDay);
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  String _dayKey(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}
