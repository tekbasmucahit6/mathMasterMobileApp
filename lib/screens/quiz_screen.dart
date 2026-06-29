import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../models/math_operation.dart';
import '../services/quiz_service.dart';
import '../services/ad_service.dart';

class QuizScreen extends StatefulWidget {
  final MathOperation operation;

  const QuizScreen({super.key, required this.operation});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen>
    with TickerProviderStateMixin {
  late Question _currentQuestion;
  int? _selectedAnswer;
  bool _showResult = false;
  int _score = 0;
  int _questionNumber = 1;

  // Each screen owns its own BannerAd instance
  BannerAd? _screenBannerAd;
  bool _isBannerAdReady = false;
  
  late AnimationController _questionAnimationController;
  late AnimationController _resultAnimationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _generateNewQuestion();
    
    // Reset question count for ads and load screen banner
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final adService = context.read<AdService>();
      adService.resetQuestionCount();
      _screenBannerAd = adService.createScreenBannerAd(
        onLoaded: (ad) {
          if (mounted) setState(() { _isBannerAdReady = true; });
        },
      );
    });
  }

  void _setupAnimations() {
    _questionAnimationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    
    _resultAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _questionAnimationController,
      curve: Curves.easeInOut,
    ));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(1.0, 0.0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _questionAnimationController,
      curve: Curves.easeOutCubic,
    ));

    _scaleAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _resultAnimationController,
      curve: Curves.elasticOut,
    ));

    _questionAnimationController.forward();
  }

  @override
  void dispose() {
    _questionAnimationController.dispose();
    _resultAnimationController.dispose();
    _screenBannerAd?.dispose();
    super.dispose();
  }

  void _generateNewQuestion() {
    setState(() {
      _currentQuestion = QuizService.generateQuestion(widget.operation);
      _selectedAnswer = null;
      _showResult = false;
    });
    _questionAnimationController.reset();
    _questionAnimationController.forward();
  }

  void _selectAnswer(int answer) {
    if (_showResult) return;

    setState(() {
      _selectedAnswer = answer;
      _showResult = true;
    });

    _resultAnimationController.forward();

    if (answer == _currentQuestion.correctAnswer) {
      setState(() {
        _score++;
      });
    }

    // Show interstitial ad
    Provider.of<AdService>(context, listen: false).showInterstitialAd();

    // Auto-advance to next question
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) {
        _resultAnimationController.reset();
        setState(() {
          _questionNumber++;
        });
        _generateNewQuestion();
      }
    });
  }

  Color _getOptionColor(int option) {
    if (!_showResult) {
      return Theme.of(context).colorScheme.surface;
    }
    
    if (option == _currentQuestion.correctAnswer) {
      return Colors.green;
    } else if (option == _selectedAnswer) {
      return Colors.red;
    }
    
    return Theme.of(context).colorScheme.surface.withOpacity(0.5);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.operation.name} Quiz'),
        backgroundColor: Theme.of(context).colorScheme.surface,
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Center(
              child: Text(
                'Score: $_score',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Theme.of(context).colorScheme.surface,
              Theme.of(context).colorScheme.primary.withOpacity(0.05),
            ],
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(
                  position: _slideAnimation,
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Question Number
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primary,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'Question $_questionNumber',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        
                        const SizedBox(height: 32),
                        
                        // Question
                        Card(
                          elevation: 8,
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(32),
                            child: Column(
                              children: [
                                Text(
                                  'What is',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleLarge
                                      ?.copyWith(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onSurface
                                            .withOpacity(0.7),
                                      ),
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      '${_currentQuestion.number1}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .displayMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                            color: Theme.of(context)
                                                .colorScheme
                                                .primary,
                                          ),
                                    ),
                                    const SizedBox(width: 16),
                                    Text(
                                      widget.operation.symbol,
                                      style: Theme.of(context)
                                          .textTheme
                                          .displayMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                            color: Theme.of(context)
                                                .colorScheme
                                                .secondary,
                                          ),
                                    ),
                                    const SizedBox(width: 16),
                                    Text(
                                      '${_currentQuestion.number2}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .displayMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                            color: Theme.of(context)
                                                .colorScheme
                                                .primary,
                                          ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  '?',
                                  style: Theme.of(context)
                                      .textTheme
                                      .displayLarge
                                      ?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: Theme.of(context)
                                            .colorScheme
                                            .tertiary,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        
                        const SizedBox(height: 32),
                        
                        // Answer Options
                        GridView.count(
                          shrinkWrap: true,
                          crossAxisCount: 2,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: 2,
                          children: _currentQuestion.options.map((option) {
                            return ScaleTransition(
                              scale: _showResult && 
                                     (option == _currentQuestion.correctAnswer ||
                                      option == _selectedAnswer)
                                  ? _scaleAnimation
                                  : const AlwaysStoppedAnimation(1.0),
                              child: Card(
                                elevation: 4,
                                child: InkWell(
                                  onTap: () => _selectAnswer(option),
                                  borderRadius: BorderRadius.circular(12),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 300),
                                    decoration: BoxDecoration(
                                      color: _getOptionColor(option),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Center(
                                      child: Text(
                                        '$option',
                                        style: Theme.of(context)
                                            .textTheme
                                            .headlineMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.bold,
                                              color: _showResult &&
                                                     (option == _currentQuestion.correctAnswer ||
                                                      option == _selectedAnswer)
                                                  ? Colors.white
                                                  : Theme.of(context)
                                                      .colorScheme
                                                      .onSurface,
                                            ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            
            // Banner Ad
            if (_isBannerAdReady && _screenBannerAd != null)
              Container(
                alignment: Alignment.center,
                width: double.infinity,
                height: _screenBannerAd!.size.height.toDouble(),
                child: AdWidget(ad: _screenBannerAd!),
              ),
          ],
        ),
      ),
    );
  }
}