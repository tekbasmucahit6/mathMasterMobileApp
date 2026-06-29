import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class StorageService extends ChangeNotifier {
  final SharedPreferences _prefs;
  
  StorageService(this._prefs);
  
  // Keys
  static const String _pointsKey = 'points';
  static const String _levelKey = 'level';
  static const String _dailyChallengeKey = 'daily_challenge';
  static const String _lastChallengeKey = 'last_challenge_date';
  static const String _leaderboardKey = 'leaderboard';
  static const String _totalQuestionsKey = 'total_questions';
  static const String _correctAnswersKey = 'correct_answers';
  static const String _streakKey = 'streak';
  static const String _bestStreakKey = 'best_streak';
  
  // Getters
  int get points => _prefs.getInt(_pointsKey) ?? 0;
  int get level => _prefs.getInt(_levelKey) ?? 1;
  bool get isDailyChallengeCompleted => _prefs.getBool(_dailyChallengeKey) ?? false;
  String get lastChallengeDate => _prefs.getString(_lastChallengeKey) ?? '';
  int get totalQuestions => _prefs.getInt(_totalQuestionsKey) ?? 0;
  int get correctAnswers => _prefs.getInt(_correctAnswersKey) ?? 0;
  int get streak => _prefs.getInt(_streakKey) ?? 0;
  int get bestStreak => _prefs.getInt(_bestStreakKey) ?? 0;
  
  // Calculate accuracy percentage
  double get accuracy {
    if (totalQuestions == 0) return 0.0;
    return (correctAnswers / totalQuestions) * 100;
  }
  
  // Calculate points needed for next level
  int get pointsForNextLevel => (level * 100);
  int get pointsToNextLevel => pointsForNextLevel - points;
  double get levelProgress => points / pointsForNextLevel;
  
  // Leaderboard
  List<LeaderboardEntry> get leaderboard {
    final String? data = _prefs.getString(_leaderboardKey);
    if (data == null) return [];
    
    final List<dynamic> jsonList = json.decode(data);
    return jsonList.map((json) => LeaderboardEntry.fromJson(json)).toList();
  }
  
  // Setters
  Future<void> addPoints(int pointsToAdd) async {
    final newPoints = points + pointsToAdd;
    await _prefs.setInt(_pointsKey, newPoints);
    
    // Check for level up
    final newLevel = (newPoints / 100).floor() + 1;
    if (newLevel > level) {
      await _prefs.setInt(_levelKey, newLevel);
    }
    
    notifyListeners();
  }
  
  Future<void> incrementQuestionStats(bool isCorrect) async {
    await _prefs.setInt(_totalQuestionsKey, totalQuestions + 1);
    
    if (isCorrect) {
      await _prefs.setInt(_correctAnswersKey, correctAnswers + 1);
      await _prefs.setInt(_streakKey, streak + 1);
      
      if (streak + 1 > bestStreak) {
        await _prefs.setInt(_bestStreakKey, streak + 1);
      }
    } else {
      await _prefs.setInt(_streakKey, 0);
    }
    
    notifyListeners();
  }
  
  Future<void> completeDailyChallenge() async {
    await _prefs.setBool(_dailyChallengeKey, true);
    await _prefs.setString(_lastChallengeKey, DateTime.now().toIso8601String());
    notifyListeners();
  }
  
  Future<void> resetDailyChallengeIfNeeded() async {
    final lastDate = lastChallengeDate;
    if (lastDate.isNotEmpty) {
      final lastChallengeDateTime = DateTime.parse(lastDate);
      final now = DateTime.now();
      
      if (now.day != lastChallengeDateTime.day ||
          now.month != lastChallengeDateTime.month ||
          now.year != lastChallengeDateTime.year) {
        await _prefs.setBool(_dailyChallengeKey, false);
        notifyListeners();
      }
    }
  }
  
  Future<void> addLeaderboardEntry(LeaderboardEntry entry) async {
    final currentLeaderboard = leaderboard;
    currentLeaderboard.add(entry);
    
    // Sort by score descending
    currentLeaderboard.sort((a, b) => b.score.compareTo(a.score));
    
    // Keep only top 10
    if (currentLeaderboard.length > 10) {
      currentLeaderboard.removeRange(10, currentLeaderboard.length);
    }
    
    final jsonList = currentLeaderboard.map((entry) => entry.toJson()).toList();
    await _prefs.setString(_leaderboardKey, json.encode(jsonList));
    notifyListeners();
  }
  
  Future<void> resetAllData() async {
    await _prefs.clear();
    notifyListeners();
  }
}

class LeaderboardEntry {
  final int score;
  final String mode;
  final DateTime date;
  final int level;
  
  LeaderboardEntry({
    required this.score,
    required this.mode,
    required this.date,
    required this.level,
  });
  
  Map<String, dynamic> toJson() => {
    'score': score,
    'mode': mode,
    'date': date.toIso8601String(),
    'level': level,
  };
  
  factory LeaderboardEntry.fromJson(Map<String, dynamic> json) => LeaderboardEntry(
    score: json['score'],
    mode: json['mode'],
    date: DateTime.parse(json['date']),
    level: json['level'],
  );
}