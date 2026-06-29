import 'package:flutter/foundation.dart';
import 'dart:math';
import 'storage_service.dart';

enum QuestionType { addition, subtraction, multiplication, division }
enum GameMode { quickQuiz, dailyChallenge, timeTrial }
enum DifficultyLevel { easy, medium, hard }

class GameService extends ChangeNotifier {
  final StorageService _storageService;
  final Random _random = Random();
  
  GameService(this._storageService);
  
  // Current game state
  Question? _currentQuestion;
  int _currentScore = 0;
  int _questionsAnswered = 0;
  int _correctAnswers = 0;
  int _timeRemaining = 60;
  bool _isGameActive = false;
  GameMode _currentMode = GameMode.quickQuiz;
  DifficultyLevel _currentDifficulty = DifficultyLevel.easy;
  
  // Getters
  Question? get currentQuestion => _currentQuestion;
  int get currentScore => _currentScore;
  int get questionsAnswered => _questionsAnswered;
  int get correctAnswers => _correctAnswers;
  int get timeRemaining => _timeRemaining;
  bool get isGameActive => _isGameActive;
  GameMode get currentMode => _currentMode;
  DifficultyLevel get currentDifficulty => _currentDifficulty;
  
  double get accuracy => questionsAnswered == 0 ? 0 : (correctAnswers / questionsAnswered) * 100;
  
  // Start a new game
  void startGame(GameMode mode, {DifficultyLevel difficulty = DifficultyLevel.easy}) {
    _currentMode = mode;
    _currentDifficulty = difficulty;
    _currentScore = 0;
    _questionsAnswered = 0;
    _correctAnswers = 0;
    _isGameActive = true;
    
    switch (mode) {
      case GameMode.quickQuiz:
        _timeRemaining = 0; // No time limit
        break;
      case GameMode.timeTrial:
        _timeRemaining = 60; // 60 seconds
        break;
      case GameMode.dailyChallenge:
        _timeRemaining = 0; // No time limit, but 10 questions max
        break;
    }
    
    generateNewQuestion();
    notifyListeners();
  }
  
  // Generate a new question based on difficulty
  void generateNewQuestion() {
    final questionTypes = QuestionType.values;
    final questionType = questionTypes[_random.nextInt(questionTypes.length)];
    
    int num1, num2, correctAnswer;
    List<int> options = [];
    
    switch (_currentDifficulty) {
      case DifficultyLevel.easy:
        (num1, num2, correctAnswer, options) = _generateEasyQuestion(questionType);
        break;
      case DifficultyLevel.medium:
        (num1, num2, correctAnswer, options) = _generateMediumQuestion(questionType);
        break;
      case DifficultyLevel.hard:
        (num1, num2, correctAnswer, options) = _generateHardQuestion(questionType);
        break;
    }
    
    _currentQuestion = Question(
      number1: num1,
      number2: num2,
      operation: questionType,
      correctAnswer: correctAnswer,
      options: options,
    );
    
    notifyListeners();
  }
  
  (int, int, int, List<int>) _generateEasyQuestion(QuestionType type) {
    int num1, num2, correctAnswer;
    
    switch (type) {
      case QuestionType.addition:
        num1 = _random.nextInt(15) + 1; // Reduced from 20 to 15
        num2 = _random.nextInt(15) + 1;
        correctAnswer = num1 + num2;
        break;
      case QuestionType.subtraction:
        num1 = _random.nextInt(15) + 5; // Reduced from 20+10 to 15+5
        num2 = _random.nextInt(num1);
        correctAnswer = num1 - num2;
        break;
      case QuestionType.multiplication:
        num1 = _random.nextInt(8) + 1; // Reduced from 10 to 8
        num2 = _random.nextInt(8) + 1;
        correctAnswer = num1 * num2;
        break;
      case QuestionType.division:
        correctAnswer = _random.nextInt(8) + 1; // Reduced from 10 to 8
        num2 = _random.nextInt(8) + 1;
        num1 = correctAnswer * num2;
        break;
    }
    
    return (num1, num2, correctAnswer, _generateOptions(correctAnswer));
  }
  
  (int, int, int, List<int>) _generateMediumQuestion(QuestionType type) {
    int num1, num2, correctAnswer;
    
    switch (type) {
      case QuestionType.addition:
        num1 = _random.nextInt(30) + 10; // Reduced from 50+20 to 30+10
        num2 = _random.nextInt(30) + 10;
        correctAnswer = num1 + num2;
        break;
      case QuestionType.subtraction:
        num1 = _random.nextInt(50) + 15; // Reduced from 80+20 to 50+15
        num2 = _random.nextInt(num1);
        correctAnswer = num1 - num2;
        break;
      case QuestionType.multiplication:
        num1 = _random.nextInt(12) + 3; // Reduced from 15+5 to 12+3
        num2 = _random.nextInt(12) + 3;
        correctAnswer = num1 * num2;
        break;
      case QuestionType.division:
        correctAnswer = _random.nextInt(15) + 3; // Reduced from 20+5 to 15+3
        num2 = _random.nextInt(12) + 2;
        num1 = correctAnswer * num2;
        break;
    }
    
    return (num1, num2, correctAnswer, _generateOptions(correctAnswer));
  }
  
  (int, int, int, List<int>) _generateHardQuestion(QuestionType type) {
    int num1, num2, correctAnswer;
    
    switch (type) {
      case QuestionType.addition:
        num1 = _random.nextInt(80) + 20; // Reduced from 200+50 to 80+20
        num2 = _random.nextInt(80) + 20;
        correctAnswer = num1 + num2;
        break;
      case QuestionType.subtraction:
        num1 = _random.nextInt(120) + 30; // Reduced from 300+100 to 120+30
        num2 = _random.nextInt(num1);
        correctAnswer = num1 - num2;
        break;
      case QuestionType.multiplication:
        num1 = _random.nextInt(18) + 5; // Reduced from 25+10 to 18+5
        num2 = _random.nextInt(18) + 5;
        correctAnswer = num1 * num2;
        break;
      case QuestionType.division:
        correctAnswer = _random.nextInt(25) + 5; // Reduced from 50+10 to 25+5
        num2 = _random.nextInt(15) + 3;
        num1 = correctAnswer * num2;
        break;
    }
    
    return (num1, num2, correctAnswer, _generateOptions(correctAnswer));
  }
  
  List<int> _generateOptions(int correctAnswer) {
    Set<int> options = {correctAnswer};
    
    while (options.length < 4) {
      int wrongAnswer;
      if (correctAnswer < 10) {
        wrongAnswer = correctAnswer + _random.nextInt(10) - 5;
      } else if (correctAnswer < 100) {
        wrongAnswer = correctAnswer + _random.nextInt(40) - 20;
      } else {
        wrongAnswer = correctAnswer + _random.nextInt(100) - 50;
      }
      
      if (wrongAnswer > 0 && wrongAnswer != correctAnswer) {
        options.add(wrongAnswer);
      }
    }
    
    List<int> shuffledOptions = options.toList();
    shuffledOptions.shuffle();
    return shuffledOptions;
  }
  
  // Answer a question
  Future<bool> answerQuestion(int selectedAnswer) async {
    if (!_isGameActive || _currentQuestion == null) return false;
    
    final isCorrect = selectedAnswer == _currentQuestion!.correctAnswer;
    _questionsAnswered++;
    
    if (isCorrect) {
      _correctAnswers++;
      int points = _calculatePoints();
      _currentScore += points;
      await _storageService.addPoints(points);
    }
    
    await _storageService.incrementQuestionStats(isCorrect);
    
    // Check if game should end
    if (_currentMode == GameMode.dailyChallenge && _questionsAnswered >= 10) {
      await _endGame();
    } else if (_currentMode == GameMode.timeTrial && _timeRemaining <= 0) {
      await _endGame();
    } else {
      generateNewQuestion();
    }
    
    notifyListeners();
    return isCorrect;
  }
  
  int _calculatePoints() {
    int basePoints = 10;
    
    // Difficulty multiplier
    switch (_currentDifficulty) {
      case DifficultyLevel.easy:
        basePoints *= 1;
        break;
      case DifficultyLevel.medium:
        basePoints *= 2;
        break;
      case DifficultyLevel.hard:
        basePoints *= 3;
        break;
    }
    
    // Time bonus for time trial
    if (_currentMode == GameMode.timeTrial && _timeRemaining > 30) {
      basePoints += 5;
    }
    
    return basePoints;
  }
  
  // Add extra time (from rewarded ad)
  void addExtraTime(int seconds) {
    _timeRemaining += seconds;
    notifyListeners();
  }

  // Add bonus points (from rewarded ads)
  Future<void> addBonusPoints(int points) async {
    _currentScore += points;
    await _storageService.addPoints(points);
    notifyListeners();
  }
  
  // Decrease time (for time trial mode)
  void decreaseTime() {
    if (_currentMode == GameMode.timeTrial && _timeRemaining > 0) {
      _timeRemaining--;
      if (_timeRemaining <= 0) {
        _endGame();
      }
      notifyListeners();
    }
  }
  
  // End the current game
  Future<void> _endGame() async {
    _isGameActive = false;
    
    // Add to leaderboard
    final entry = LeaderboardEntry(
      score: _currentScore,
      mode: _currentMode.toString().split('.').last,
      date: DateTime.now(),
      level: _storageService.level,
    );
    
    await _storageService.addLeaderboardEntry(entry);
    
    // Complete daily challenge if applicable
    if (_currentMode == GameMode.dailyChallenge) {
      await _storageService.completeDailyChallenge();
    }
    
    notifyListeners();
  }
  
  // Manually end game
  void endGame() {
    _endGame();
  }
  
  // Get hint (remove one wrong answer)
  List<int> getHint() {
    if (_currentQuestion == null) return [];
    
    final options = List<int>.from(_currentQuestion!.options);
    final correctAnswer = _currentQuestion!.correctAnswer;
    
    // Remove one wrong answer
    options.removeWhere((option) => option != correctAnswer);
    if (options.length > 2) {
      final wrongAnswers = options.where((option) => option != correctAnswer).toList();
      if (wrongAnswers.isNotEmpty) {
        options.remove(wrongAnswers.first);
      }
    }
    
    return options;
  }
}

class Question {
  final int number1;
  final int number2;
  final QuestionType operation;
  final int correctAnswer;
  final List<int> options;
  
  Question({
    required this.number1,
    required this.number2,
    required this.operation,
    required this.correctAnswer,
    required this.options,
  });
  
  String get operationSymbol {
    switch (operation) {
      case QuestionType.addition:
        return '+';
      case QuestionType.subtraction:
        return '-';
      case QuestionType.multiplication:
        return '×';
      case QuestionType.division:
        return '÷';
    }
  }
  
  String get operationName {
    switch (operation) {
      case QuestionType.addition:
        return 'Addition';
      case QuestionType.subtraction:
        return 'Subtraction';
      case QuestionType.multiplication:
        return 'Multiplication';
      case QuestionType.division:
        return 'Division';
    }
  }
}