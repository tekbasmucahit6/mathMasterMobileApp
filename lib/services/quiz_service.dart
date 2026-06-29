import 'dart:math';
import '../models/math_operation.dart';

class QuizService {
  static final Random _random = Random();

  static Question generateQuestion(MathOperation operation) {
    int number1, number2, correctAnswer;
    
    switch (operation) {
      case MathOperation.addition:
        number1 = _random.nextInt(50) + 1;
        number2 = _random.nextInt(50) + 1;
        correctAnswer = number1 + number2;
        break;
      case MathOperation.subtraction:
        number1 = _random.nextInt(50) + 25; // Ensure positive result
        number2 = _random.nextInt(number1);
        correctAnswer = number1 - number2;
        break;
      case MathOperation.multiplication:
        number1 = _random.nextInt(12) + 1;
        number2 = _random.nextInt(12) + 1;
        correctAnswer = number1 * number2;
        break;
      case MathOperation.division:
        // Generate division that results in whole numbers
        correctAnswer = _random.nextInt(12) + 1;
        number2 = _random.nextInt(12) + 1;
        number1 = correctAnswer * number2;
        break;
    }

    List<int> options = _generateOptions(correctAnswer, operation);
    
    return Question(
      number1: number1,
      number2: number2,
      operation: operation,
      correctAnswer: correctAnswer,
      options: options,
    );
  }

  static List<int> _generateOptions(int correctAnswer, MathOperation operation) {
    Set<int> options = {correctAnswer};
    
    while (options.length < 4) {
      int wrongAnswer;
      switch (operation) {
        case MathOperation.addition:
          wrongAnswer = correctAnswer + _random.nextInt(20) - 10;
          break;
        case MathOperation.subtraction:
          wrongAnswer = correctAnswer + _random.nextInt(20) - 10;
          break;
        case MathOperation.multiplication:
          wrongAnswer = correctAnswer + _random.nextInt(30) - 15;
          break;
        case MathOperation.division:
          wrongAnswer = correctAnswer + _random.nextInt(10) - 5;
          break;
      }
      
      if (wrongAnswer > 0) {
        options.add(wrongAnswer);
      }
    }
    
    List<int> shuffledOptions = options.toList();
    shuffledOptions.shuffle();
    return shuffledOptions;
  }
}