import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:confetti/confetti.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../services/game_service.dart';
import '../services/storage_service.dart';
import '../services/ad_service.dart';
import '../utils/app_theme.dart';
import 'game_result_screen.dart';

class DailyChallengeScreen extends StatefulWidget {
  const DailyChallengeScreen({super.key});

  @override
  State<DailyChallengeScreen> createState() => _DailyChallengeScreenState();
}

class _DailyChallengeScreenState extends State<DailyChallengeScreen>
    with TickerProviderStateMixin {
  late AnimationController _questionController;
  late AnimationController _answerController;
  late ConfettiController _confettiController;

  // Each screen owns its own BannerAd instance to avoid "already in tree" error
  BannerAd? _screenBannerAd;
  bool _isBannerAdReady = false;
  
  int? _selectedAnswer;
  bool _showResult = false;
  bool _isCorrect = false;

  @override
  void initState() {
    super.initState();
    _questionController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _answerController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _confettiController = ConfettiController(
      duration: const Duration(milliseconds: 600),
    );

    // Load this screen's own banner ad and defer startGame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _screenBannerAd = context.read<AdService>().createScreenBannerAd(
        onLoaded: (ad) {
          if (mounted) setState(() { _isBannerAdReady = true; });
        },
      );
      _startChallenge();
    });
  }

  @override
  void dispose() {
    _questionController.dispose();
    _answerController.dispose();
    _confettiController.dispose();
    _screenBannerAd?.dispose();
    super.dispose();
  }

  void _startChallenge() {
    context.read<GameService>().startGame(
      GameMode.dailyChallenge,
      difficulty: DifficultyLevel.medium,
    );
    _questionController.forward();
  }

  void _selectAnswer(int answer) async {
    if (_showResult) return;

    final gameService = context.read<GameService>();
    
    // Immediately answer and move to next question without showing any result
    await gameService.answerQuestion(answer);
    
    // Show interstitial ad every 7 questions
    if (gameService.questionsAnswered % 7 == 0) {
      context.read<AdService>().showInterstitialAd();
    }

    // Check if challenge is complete
    if (gameService.questionsAnswered >= 10) {
      if (mounted) {
        _completeChallenge();
      }
    } else {
      // Immediately go to next question
      if (mounted) {
        _nextQuestion();
      }
    }
  }

  void _nextQuestion() {
    // Immediately reset all states and generate new question
    setState(() {
      _selectedAnswer = null;
      _showResult = false;
      _isCorrect = false;
    });
    // Reset controllers and forward to show new question
    _answerController.reset();
    _questionController.reset();
    _questionController.forward();
  }

  void _completeChallenge() {
    final gameService = context.read<GameService>();
    
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => GameResultScreen(
          score: gameService.currentScore,
          questionsAnswered: gameService.questionsAnswered,
          correctAnswers: gameService.correctAnswers,
          mode: 'Daily Challenge',
          isChallenge: true,
        ),
      ),
    );
  }

  Color _getOptionColor(int option) {
    // Always return white - never show correct/incorrect colors
    return Colors.white;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily Challenge'),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0xFFF0FDF4),
                        Color(0xFFDCFCE7),
                      ],
                    ),
                  ),
                  child: SafeArea(
                    bottom: false,
                    child: Column(
                      children: [
                        _buildHeader(),
                        _buildProgressIndicator(),
                        Expanded(child: _buildQuestionArea()),
                      ],
                    ),
                  ),
                ),
              ),
              // Fixed banner ad at bottom
              _buildBannerAd(),
            ],
          ),
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirection: 3.14 / 2,
              maxBlastForce: 5,
              minBlastForce: 2,
              emissionFrequency: 0.05,
              numberOfParticles: 50,
              gravity: 0.05,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: AppTheme.successGradient,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.calendar_today,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Daily Challenge',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                Text(
                  '10 questions • Double points',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
          Consumer<GameService>(
            builder: (context, gameService, child) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: AppTheme.successColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Score: ${gameService.currentScore}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.successColor,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Consumer<GameService>(
      builder: (context, gameService, child) {
        final progress = gameService.questionsAnswered / 10;
        
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Question ${gameService.questionsAnswered + 1} of 10',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  Text(
                    '${(progress * 100).toInt()}%',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppTheme.successColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: progress,
                backgroundColor: Colors.grey.shade200,
                valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.successColor),
                minHeight: 6,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildQuestionArea() {
    return Consumer<GameService>(
      builder: (context, gameService, child) {
        final question = gameService.currentQuestion;
        if (question == null) {
          return const Center(child: CircularProgressIndicator());
        }

        return AnimatedBuilder(
          animation: _questionController,
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(
                (1 - _questionController.value) * 300,
                0,
              ),
              child: Opacity(
                opacity: _questionController.value,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(height: 20),
                        _buildQuestionCard(question),
                        const SizedBox(height: 30),
                        _buildAnswerOptions(question),
                        const SizedBox(height: 20),
                        _buildRewardedAdButtons(),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildQuestionCard(Question question) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppTheme.successColor.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: AppTheme.successColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              question.operationName,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppTheme.successColor,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${question.number1}',
                style: const TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryColor,
                ),
              ),
              const SizedBox(width: 20),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: AppTheme.successGradient,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  question.operationSymbol,
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 20),
              Text(
                '${question.number2}',
                style: const TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Text(
            '?',
            style: TextStyle(
              fontSize: 48,
              fontWeight: FontWeight.bold,
              color: AppTheme.successColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnswerOptions(Question question) {
    return GridView.count(
      shrinkWrap: true,
      crossAxisCount: 2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 2,
      children: question.options.map((option) {
        return AnimatedBuilder(
          animation: _answerController,
          builder: (context, child) {
            final scale = _showResult && 
                (option == question.correctAnswer || option == _selectedAnswer)
                ? 1.0 + (_answerController.value * 0.1)
                : 1.0;
            
            return Transform.scale(
              scale: scale,
              child: GestureDetector(
                onTap: () => _selectAnswer(option),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  decoration: BoxDecoration(
                    color: _getOptionColor(option),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: _getOptionColor(option).withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      '$option',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: _showResult &&
                            (option == question.correctAnswer || option == _selectedAnswer)
                            ? Colors.white
                            : Colors.black87,
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      }).toList(),
    );
  }

  Widget _buildBannerAd() {
    if (_isBannerAdReady && _screenBannerAd != null) {
      return Container(
        alignment: Alignment.center,
        width: double.infinity,
        height: _screenBannerAd!.size.height.toDouble(),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          border: Border(
            top: BorderSide(color: Colors.grey.shade300, width: 1),
          ),
        ),
        child: AdWidget(ad: _screenBannerAd!),
      );
    }
    return Container(
      height: 50,
      color: Colors.grey.shade100,
      child: const Center(
        child: Text(
          'Loading ad...',
          style: TextStyle(color: Colors.grey, fontSize: 12),
        ),
      ),
    );
  }

  Widget _buildRewardedAdButtons() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFE8F5E8),
            Color(0xFFE0F2F1),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFF4CAF50),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.green.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFC8E6C9),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.card_giftcard,
                  color: Color(0xFF2E7D32),
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                '🏆 Challenge Rewards',
                style: TextStyle(
                  color: Color(0xFF2E7D32),
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildRewardButton(
                  icon: Icons.lightbulb,
                  title: '💡 Hint',
                  subtitle: 'Remove wrong answer',
                  primaryColor: const Color(0xFFFF9800),
                  secondaryColor: const Color(0xFFFFF3E0),
                  onTap: _showHint,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildRewardButton(
                  icon: Icons.stars,
                  title: '⭐ +50 Points',
                  subtitle: 'Bonus points',
                  primaryColor: const Color(0xFF4CAF50),
                  secondaryColor: const Color(0xFFE8F5E8),
                  onTap: _showRewardedInterstitial,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRewardButton({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color primaryColor,
    required Color secondaryColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: primaryColor,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: primaryColor.withOpacity(0.2),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: secondaryColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: primaryColor,
                size: 28,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                color: primaryColor,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 12,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _showHint() async {
    if (!mounted) return;
    final adService = context.read<AdService>();

    if (adService.isRewardedAdReady) {
      final bool? watchAd = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('💡 Get a Hint'),
          content: const Text('Watch a short ad to remove one wrong answer?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('No Thanks'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Watch Ad'),
            ),
          ],
        ),
      );

      if (watchAd == true) {
        final rewarded = await adService.showRewardedAd(
          onRewardEarned: () {
            if (!mounted) return;
            context.read<GameService>().getHint();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('💡 Hint: One wrong answer removed!'),
                backgroundColor: AppTheme.successColor,
                behavior: SnackBarBehavior.floating,
                duration: Duration(seconds: 2),
              ),
            );
          },
        );

        if (!rewarded && mounted) {
          context.read<GameService>().getHint();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('💡 Hint applied! (Ad could not load)'),
              backgroundColor: AppTheme.warningColor,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
      return;
    }

    // Reklam hazır değil → kullanıcıya seçenek sun
    if (!mounted) return;
    final bool? skipAd = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('💡 Hint'),
        content: const Text(
          'The ad is not ready yet.\nYou can wait a moment and try again, or use the hint without watching an ad.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Try Again Later'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Use Hint Anyway'),
          ),
        ],
      ),
    );

    if (skipAd == true && mounted) {
      context.read<GameService>().getHint();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('💡 Hint applied!'),
          backgroundColor: AppTheme.successColor,
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 2),
        ),
      );
    }

    adService.loadRewardedInterstitialAd();
  }

  void _showRewardedInterstitial() async {
    final adService = context.read<AdService>();
    
    // Show dialog for rewarded interstitial (extra points)
    final bool? watchAd = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('🎁 Bonus Points'),
          content: const Text('Watch an ad to earn 50 bonus points?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Skip'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Earn Points'),
            ),
          ],
        );
      },
    );
    
    if (watchAd == true && adService.isRewardedInterstitialAdReady) {
      await adService.showRewardedInterstitialAd(
        onRewardEarned: () {
          // Give bonus points
          context.read<GameService>().addBonusPoints(50);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('🎉 +50 Bonus Points Earned!'),
              backgroundColor: AppTheme.successColor,
              behavior: SnackBarBehavior.floating,
            ),
          );
        },
      );
    }
  }
}