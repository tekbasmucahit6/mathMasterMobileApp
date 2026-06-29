import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/storage_service.dart';
import '../services/ad_service.dart';
import '../services/game_service.dart';
import '../utils/app_theme.dart';
import '../widgets/animated_counter.dart';
import '../widgets/level_progress_bar.dart';
import '../widgets/stat_card.dart';
import 'quick_quiz_screen.dart';
import 'daily_challenge_screen.dart';
import 'leaderboard_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;

  // Each screen owns its own BannerAd instance
  BannerAd? _screenBannerAd;
  bool _isBannerAdReady = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);

    // Initialize ads and reset daily challenge if needed
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<AdService>().initializeAds();
      context.read<StorageService>().resetDailyChallengeIfNeeded();
      _screenBannerAd = context.read<AdService>().createScreenBannerAd(
        onLoaded: (ad) {
          if (mounted) setState(() { _isBannerAdReady = true; });
        },
      );
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _screenBannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFFF8FAFC),
                    Color(0xFFE2E8F0),
                  ],
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeader(),
                      const SizedBox(height: 30),
                      _buildLevelSection(),
                      const SizedBox(height: 30),
                      _buildStatsSection(),
                      const SizedBox(height: 30),
                      _buildGameModes(),
                      const SizedBox(height: 30),
                      _buildPrivacyPolicyLink(),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),
          ),
          // Fixed banner ad at bottom
          _buildBannerAd(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Consumer<StorageService>(
      builder: (context, storage, child) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(
                      'lib/images/logo.png',
                      width: 50,
                      height: 50,
                      fit: BoxFit.cover,
                    ),
                  ),
                ).animate().fadeIn(duration: 600.ms).scale(begin: const Offset(0.5, 0.5)),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome back!',
                      style: AppTextStyles.body1.copyWith(
                        color: Colors.grey[600],
                      ),
                    ).animate().fadeIn(duration: 600.ms).slideX(begin: -0.3),
                    const SizedBox(height: 4),
                    Text(
                      'MathMaster',
                      style: AppTextStyles.heading1.copyWith(
                        background: Paint()
                          ..shader = AppTheme.primaryGradient.createShader(
                            const Rect.fromLTWH(0, 0, 200, 70),
                          ),
                      ),
                    ).animate().fadeIn(delay: 200.ms, duration: 600.ms).slideX(begin: -0.3),
                  ],
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryColor.withOpacity(0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.stars, color: Colors.white, size: 20),
                  const SizedBox(width: 8),
                  AnimatedCounter(
                    value: storage.points,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ).animate().fadeIn(delay: 400.ms, duration: 600.ms).scale(begin: const Offset(0.8, 0.8)),
          ],
        );
      },
    );
  }

  Widget _buildLevelSection() {
    return Consumer<StorageService>(
      builder: (context, storage, child) {
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 20,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Level ${storage.level}',
                    style: AppTextStyles.heading2,
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppTheme.successColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${storage.pointsToNextLevel} to next level',
                      style: AppTextStyles.caption.copyWith(
                        color: AppTheme.successColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              LevelProgressBar(
                progress: storage.levelProgress,
                level: storage.level,
              ),
            ],
          ),
        ).animate().fadeIn(delay: 600.ms, duration: 600.ms).slideY(begin: 0.3);
      },
    );
  }

  Widget _buildStatsSection() {
    return Consumer<StorageService>(
      builder: (context, storage, child) {
        return Row(
          children: [
            Expanded(
              child: StatCard(
                icon: Icons.quiz,
                title: 'Questions',
                value: storage.totalQuestions.toString(),
                color: AppTheme.primaryColor,
              ).animate().fadeIn(delay: 800.ms, duration: 600.ms).slideY(begin: 0.3),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: StatCard(
                icon: Icons.check_circle,
                title: 'Accuracy',
                value: '${storage.accuracy.toStringAsFixed(1)}%',
                color: AppTheme.successColor,
              ).animate().fadeIn(delay: 900.ms, duration: 600.ms).slideY(begin: 0.3),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: StatCard(
                icon: Icons.local_fire_department,
                title: 'Streak',
                value: storage.streak.toString(),
                color: AppTheme.warningColor,
              ).animate().fadeIn(delay: 1000.ms, duration: 600.ms).slideY(begin: 0.3),
            ),
          ],
        );
      },
    );
  }

  Widget _buildGameModes() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Game Modes',
          style: AppTextStyles.heading2,
        ).animate().fadeIn(delay: 1100.ms, duration: 600.ms),
        const SizedBox(height: 20),
        _buildQuickQuizCard(),
        const SizedBox(height: 16),
        _buildDailyChallengeCard(),
        const SizedBox(height: 16),
        _buildLeaderboardCard(),
      ],
    );
  }

  Widget _buildQuickQuizCard() {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const QuickQuizScreen(),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: AppTheme.primaryGradient,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppTheme.primaryColor.withOpacity(0.3),
              blurRadius: 15,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.flash_on,
                color: Colors.white,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Quick Quiz',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Test your skills with unlimited questions',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              color: Colors.white,
              size: 20,
            ),
          ],
        ),
      ).animate().fadeIn(delay: 1200.ms, duration: 600.ms).slideX(begin: 0.3),
    );
  }

  Widget _buildDailyChallengeCard() {
    return Consumer<StorageService>(
      builder: (context, storage, child) {
        final isCompleted = storage.isDailyChallengeCompleted;
        
        return GestureDetector(
          onTap: isCompleted ? null : () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const DailyChallengeScreen(),
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: isCompleted 
                ? LinearGradient(
                    colors: [Colors.grey.shade300, Colors.grey.shade400],
                  )
                : AppTheme.successGradient,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: (isCompleted ? Colors.grey : AppTheme.successColor)
                      .withOpacity(0.3),
                  blurRadius: 15,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    isCompleted ? Icons.check_circle : Icons.calendar_today,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isCompleted ? 'Challenge Complete!' : 'Daily Challenge',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isCompleted 
                          ? 'Come back tomorrow for a new challenge'
                          : '10 questions • Extra rewards',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                if (!isCompleted) ...[
                  AnimatedBuilder(
                    animation: _pulseController,
                    builder: (context, child) {
                      return Transform.scale(
                        scale: 1.0 + (_pulseController.value * 0.1),
                        child: const Icon(
                          Icons.arrow_forward_ios,
                          color: Colors.white,
                          size: 20,
                        ),
                      );
                    },
                  ),
                ],
              ],
            ),
          ).animate().fadeIn(delay: 1300.ms, duration: 600.ms).slideX(begin: 0.3),
        );
      },
    );
  }

  Widget _buildLeaderboardCard() {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const LeaderboardScreen(),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: AppTheme.warningGradient,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppTheme.warningColor.withOpacity(0.3),
              blurRadius: 15,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.leaderboard,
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
                    'Leaderboard',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'View your best scores and achievements',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              color: Colors.white,
              size: 20,
            ),
          ],
        ),
      ).animate().fadeIn(delay: 1400.ms, duration: 600.ms).slideX(begin: 0.3),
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

  Widget _buildPrivacyPolicyLink() {
    return Center(
      child: TextButton(
        onPressed: () async {
          final Uri url = Uri.parse('https://math-master-2ta2f1ux2-tekbasmucahits-projects.vercel.app/privacy-policy');
          if (await canLaunchUrl(url)) {
            await launchUrl(url, mode: LaunchMode.externalApplication);
          } else {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Privacy Policy linkini açamadık. Lütfen daha sonra tekrar deneyin.'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            }
          }
        },
        child: const Text(
          'Privacy Policy',
          style: TextStyle(
            color: AppTheme.primaryColor,
            fontSize: 14,
            decoration: TextDecoration.underline,
          ),
        ),
      ),
    ).animate().fadeIn(delay: 1600.ms, duration: 600.ms);
  }
}