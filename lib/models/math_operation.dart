enum MathOperation {
  addition('+', 'Addition'),
  subtraction('-', 'Subtraction'),
  multiplication('×', 'Multiplication'),
  division('÷', 'Division');

  const MathOperation(this.symbol, this.name);
  
  final String symbol;
  final String name;
}

class Question {
  final int number1;
  final int number2;
  final MathOperation operation;
  final int correctAnswer;
  final List<int> options;

  Question({
    required this.number1,
    required this.number2,
    required this.operation,
    required this.correctAnswer,
    required this.options,
  });
}