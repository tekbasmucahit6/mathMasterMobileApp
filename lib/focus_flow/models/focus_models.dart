import 'package:flutter/material.dart';

enum FocusMode { pomodoro, shortBreak, longBreak }

enum TimerPhase { idle, running, paused }

extension FocusModeCopy on FocusMode {
  String get title {
    switch (this) {
      case FocusMode.pomodoro:
        return 'Pomodoro';
      case FocusMode.shortBreak:
        return 'Short Break';
      case FocusMode.longBreak:
        return 'Long Break';
    }
  }

  String get completionTitle {
    switch (this) {
      case FocusMode.pomodoro:
        return 'Pomodoro Complete';
      case FocusMode.shortBreak:
        return 'Short Break Complete';
      case FocusMode.longBreak:
        return 'Long Break Complete';
    }
  }
}

class FocusSettings {
  final int pomodoroMinutes;
  final int shortBreakMinutes;
  final int longBreakMinutes;
  final int dailyGoal;
  final ThemeMode themeMode;
  final String notificationSound;

  const FocusSettings({
    required this.pomodoroMinutes,
    required this.shortBreakMinutes,
    required this.longBreakMinutes,
    required this.dailyGoal,
    required this.themeMode,
    required this.notificationSound,
  });

  factory FocusSettings.defaults() => const FocusSettings(
        pomodoroMinutes: 25,
        shortBreakMinutes: 5,
        longBreakMinutes: 15,
        dailyGoal: 5,
        themeMode: ThemeMode.system,
        notificationSound: 'Soft chime',
      );

  int minutesFor(FocusMode mode) {
    switch (mode) {
      case FocusMode.pomodoro:
        return pomodoroMinutes;
      case FocusMode.shortBreak:
        return shortBreakMinutes;
      case FocusMode.longBreak:
        return longBreakMinutes;
    }
  }

  FocusSettings copyWith({
    int? pomodoroMinutes,
    int? shortBreakMinutes,
    int? longBreakMinutes,
    int? dailyGoal,
    ThemeMode? themeMode,
    String? notificationSound,
  }) {
    return FocusSettings(
      pomodoroMinutes: pomodoroMinutes ?? this.pomodoroMinutes,
      shortBreakMinutes: shortBreakMinutes ?? this.shortBreakMinutes,
      longBreakMinutes: longBreakMinutes ?? this.longBreakMinutes,
      dailyGoal: dailyGoal ?? this.dailyGoal,
      themeMode: themeMode ?? this.themeMode,
      notificationSound: notificationSound ?? this.notificationSound,
    );
  }

  Map<String, dynamic> toJson() => {
        'pomodoroMinutes': pomodoroMinutes,
        'shortBreakMinutes': shortBreakMinutes,
        'longBreakMinutes': longBreakMinutes,
        'dailyGoal': dailyGoal,
        'themeMode': themeMode.name,
        'notificationSound': notificationSound,
      };

  factory FocusSettings.fromJson(Map<String, dynamic> json) {
    final defaults = FocusSettings.defaults();
    return FocusSettings(
      pomodoroMinutes: json['pomodoroMinutes'] ?? defaults.pomodoroMinutes,
      shortBreakMinutes: json['shortBreakMinutes'] ?? defaults.shortBreakMinutes,
      longBreakMinutes: json['longBreakMinutes'] ?? defaults.longBreakMinutes,
      dailyGoal: json['dailyGoal'] ?? defaults.dailyGoal,
      themeMode: ThemeMode.values.firstWhere(
        (mode) => mode.name == json['themeMode'],
        orElse: () => defaults.themeMode,
      ),
      notificationSound: json['notificationSound'] ?? defaults.notificationSound,
    );
  }
}

class FocusSession {
  final String id;
  final DateTime startedAt;
  final DateTime completedAt;
  final int plannedMinutes;
  final int focusedSeconds;
  final FocusMode mode;

  const FocusSession({
    required this.id,
    required this.startedAt,
    required this.completedAt,
    required this.plannedMinutes,
    required this.focusedSeconds,
    required this.mode,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'startedAt': startedAt.toIso8601String(),
        'completedAt': completedAt.toIso8601String(),
        'plannedMinutes': plannedMinutes,
        'focusedSeconds': focusedSeconds,
        'mode': mode.name,
      };

  factory FocusSession.fromJson(Map<String, dynamic> json) {
    return FocusSession(
      id: json['id'],
      startedAt: DateTime.parse(json['startedAt']),
      completedAt: DateTime.parse(json['completedAt']),
      plannedMinutes: json['plannedMinutes'],
      focusedSeconds: json['focusedSeconds'],
      mode: FocusMode.values.firstWhere(
        (mode) => mode.name == json['mode'],
        orElse: () => FocusMode.pomodoro,
      ),
    );
  }
}

class DailyFocusSummary {
  final DateTime day;
  final int focusSeconds;
  final int completedSessions;
  final int goal;

  const DailyFocusSummary({
    required this.day,
    required this.focusSeconds,
    required this.completedSessions,
    required this.goal,
  });

  double get completionRate {
    if (goal == 0) return 0;
    return (completedSessions / goal).clamp(0, 1);
  }
}

class AmbientSound {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool premium;
  final int durationMinutes;

  const AmbientSound({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.premium,
    required this.durationMinutes,
  });
}
