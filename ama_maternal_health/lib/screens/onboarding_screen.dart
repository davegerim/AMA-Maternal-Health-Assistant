import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/theme.dart';
import 'dart:math' as math;

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({Key? key}) : super(key: key);

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with TickerProviderStateMixin {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  late AnimationController _floatingController;

  final List<OnboardingPage> _pages = [
    OnboardingPage(
      title: 'እንኳን ወደ AMA በደህና መጡ',
      titleEn: 'Welcome to AMA',
      subtitle: 'The Radiant Mother\'s Companion',
      description:
          'Your AI-powered maternal health assistant, designed with Ethiopian mothers in mind. Get personalized guidance, track your pregnancy, and access emergency support - all offline.',
      descriptionAm:
          'የእርስዎ የእናቶች ጤንነት AI አጋር፣ ለኢትዮጵያዊያን እናቶች የተዘጋጀ። ግላዊ መመሪያ ያግኙ፣ እርግዝናዎን ይከታተሉ እና የአደጋ ጊዜ ድጋፍ ያግኙ - ሁሉም ከኢንተርኔት ውጭ።',
      icon: Icons.pregnant_woman,
      gradient: AppTheme.sunriseGradient,
      illustration: 'welcome',
    ),
    OnboardingPage(
      title: 'ዘመናዊ AI አጋር',
      titleEn: 'Offline AI Assistant',
      subtitle: 'Smart Health Monitoring',
      description:
          'Our AI works without internet to detect danger signs, provide health tips, and guide you through your pregnancy journey with Ethiopian cultural sensitivity.',
      descriptionAm:
          'የእኛ AI ከኢንተርኔት ውጭ ይሰራል የአደጋ ምልክቶችን ለመለየት፣ የጤንነት ምክሮችን ለመስጠት እና በእርግዝና ጉዞዎ ውስጥ በኢትዮጵያዊ ባህል ስሜት ይመራዎታል።',
      icon: Icons.psychology,
      gradient: AppTheme.motherlyGradient,
      illustration: 'ai_assistant',
    ),
    OnboardingPage(
      title: 'በአማርኛ ይነጋገሩ',
      titleEn: 'Voice in Your Language',
      subtitle: 'Speak Naturally',
      description:
          'Ask questions and get answers in Amharic, Afaan Oromo, or English. AMA understands and responds to help you feel confident and supported.',
      descriptionAm:
          'በአማርኛ፣ በአፋን ኦሮሞ ወይም በእንግሊዝኛ ጥያቄዎችን ይጠይቁ እና መልሶችን ያግኙ። AMA ይረዳል እና እርስዎ በራስ መተማመን እንዲሰማዎት ይረዳል።',
      icon: Icons.record_voice_over,
      gradient: AppTheme.goldenGradient,
      illustration: 'voice_assistant',
    ),
    OnboardingPage(
      title: 'የአደጋ ጊዜ ድጋፍ',
      titleEn: 'Emergency Support',
      subtitle: 'Always Protected',
      description:
          'Instant alerts to nearby health centers and community health workers when you need urgent care. Your safety is our priority.',
      descriptionAm:
          'አስቸኳይ እንክብካቤ በሚያስፈልግዎት ጊዜ ወደ አቅራቢያዎ ያሉ የጤና ማዕከሎች እና የማህበረሰብ ጤና ባለሙያዎች ፈጣን ማንቂያዎች። የእርስዎ ደህንነት የእኛ ቅድሚያ ነው።',
      icon: Icons.emergency,
      gradient: const LinearGradient(
        colors: [AppTheme.dangerRed, AppTheme.warningOrange, AppTheme.warmGold],
      ),
      illustration: 'emergency',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _floatingController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );
    _floatingController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _floatingController.dispose();
    super.dispose();
  }

  Future<void> _completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('has_completed_onboarding', true);

    if (mounted) {
      Navigator.pushReplacementNamed(context, '/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _currentPage = index;
              });
            },
            itemCount: _pages.length,
            itemBuilder: (context, index) {
              return _buildPage(_pages[index], index);
            },
          ),

          // Ethiopian pattern overlay
          Positioned.fill(
            child: CustomPaint(
              painter: EthiopianBorderPainter(),
            ),
          ),

          // Page indicators with Ethiopian styling
          Positioned(
            bottom: 140,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _pages.length,
                (index) => _buildPageIndicator(index),
              ),
            ),
          ),

          // Navigation buttons
          Positioned(
            bottom: 40,
            left: 20,
            right: 20,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (_currentPage > 0)
                  Container(
                    decoration: BoxDecoration(
                      gradient: AppTheme.goldenGradient,
                      borderRadius: BorderRadius.circular(25),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.richGold.withOpacity(0.3),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: TextButton(
                      onPressed: () {
                        _pageController.previousPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      },
                      child: const Text(
                        'ተመለስ',
                        style: TextStyle(
                          color: AppTheme.deepViolet,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  )
                else
                  const SizedBox(),
                Container(
                  decoration: BoxDecoration(
                    gradient: AppTheme.motherlyGradient,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.deepViolet.withOpacity(0.4),
                        blurRadius: 15,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: ElevatedButton(
                    onPressed: () {
                      if (_currentPage == _pages.length - 1) {
                        _completeOnboarding();
                      } else {
                        _pageController.nextPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 40, vertical: 15),
                    ),
                    child: Text(
                      _currentPage == _pages.length - 1 ? 'ጀምር' : 'ቀጣይ',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPage(OnboardingPage page, int index) {
    return Container(
      decoration: BoxDecoration(gradient: page.gradient),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(30),
          child: Column(
            children: [
              const SizedBox(height: 40),

              // Floating illustration
              Expanded(
                flex: 3,
                child: AnimatedBuilder(
                  animation: _floatingController,
                  builder: (context, child) {
                    return Transform.translate(
                      offset: Offset(
                          0,
                          math.sin(_floatingController.value * 2 * math.pi) *
                              10),
                      child: _buildIllustration(page.illustration),
                    );
                  },
                ),
              ),

              // Content
              Expanded(
                flex: 2,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Amharic title
                    Text(
                      page.title,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        shadows: [
                          Shadow(
                            color: Colors.black26,
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 10),

                    // English title
                    Text(
                      page.titleEn,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: Colors.white.withOpacity(0.9),
                      ),
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 15),

                    // Subtitle
                    Text(
                      page.subtitle,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                        color: Colors.white.withOpacity(0.8),
                      ),
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 25),

                    // Description
                    Text(
                      page.description,
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.white.withOpacity(0.9),
                        height: 1.6,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIllustration(String type) {
    switch (type) {
      case 'welcome':
        return _buildWelcomeIllustration();
      case 'ai_assistant':
        return _buildAIIllustration();
      case 'voice_assistant':
        return _buildVoiceIllustration();
      case 'emergency':
        return _buildEmergencyIllustration();
      default:
        return _buildWelcomeIllustration();
    }
  }

  Widget _buildWelcomeIllustration() {
    return Container(
      width: 250,
      height: 250,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: AppTheme.radiantMotherGradient,
        boxShadow: [
          BoxShadow(
            color: AppTheme.warmGold.withOpacity(0.4),
            blurRadius: 30,
            spreadRadius: 10,
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Radiating lines
          CustomPaint(
            size: const Size(250, 250),
            painter: RadiantLinesPainter(),
          ),

          // Mother silhouette
          Container(
            width: 150,
            height: 150,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppTheme.deepViolet,
            ),
            child: const Icon(
              Icons.pregnant_woman,
              size: 80,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAIIllustration() {
    return Container(
      width: 250,
      height: 250,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Brain/AI representation
          Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppTheme.motherlyGradient,
              boxShadow: [
                BoxShadow(
                  color: AppTheme.deepViolet.withOpacity(0.3),
                  blurRadius: 20,
                ),
              ],
            ),
            child: const Icon(
              Icons.psychology,
              size: 100,
              color: Colors.white,
            ),
          ),

          // Floating particles
          ...List.generate(8, (index) {
            final angle = (index * 45) * (math.pi / 180);
            return Positioned(
              left: 125 + 80 * math.cos(angle) - 10,
              top: 125 + 80 * math.sin(angle) - 10,
              child: Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.warmGold,
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.warmGold.withOpacity(0.5),
                      blurRadius: 10,
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildVoiceIllustration() {
    return Container(
      width: 250,
      height: 250,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Sound waves
          ...List.generate(4, (index) {
            return Container(
              width: 100 + (index * 40).toDouble(),
              height: 100 + (index * 40).toDouble(),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withOpacity(0.3 - index * 0.05),
                  width: 3,
                ),
              ),
            );
          }),

          // Microphone
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppTheme.goldenGradient,
            ),
            child: const Icon(
              Icons.mic,
              size: 40,
              color: AppTheme.deepViolet,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmergencyIllustration() {
    return Container(
      width: 250,
      height: 250,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Emergency cross
          Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppTheme.dangerRed,
              boxShadow: [
                BoxShadow(
                  color: AppTheme.dangerRed.withOpacity(0.4),
                  blurRadius: 20,
                ),
              ],
            ),
            child: const Icon(
              Icons.local_hospital,
              size: 100,
              color: Colors.white,
            ),
          ),

          // Pulsing effect
          ...List.generate(3, (index) {
            return Container(
              width: 220 + (index * 20).toDouble(),
              height: 220 + (index * 20).toDouble(),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppTheme.dangerRed.withOpacity(0.3 - index * 0.1),
                  width: 2,
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildPageIndicator(int index) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 6),
      width: _currentPage == index ? 30 : 12,
      height: 12,
      decoration: BoxDecoration(
        gradient: _currentPage == index ? AppTheme.goldenGradient : null,
        color: _currentPage == index ? null : Colors.white.withOpacity(0.4),
        borderRadius: BorderRadius.circular(6),
        boxShadow: _currentPage == index
            ? [
                BoxShadow(
                  color: AppTheme.warmGold.withOpacity(0.5),
                  blurRadius: 8,
                ),
              ]
            : null,
      ),
    );
  }
}

class OnboardingPage {
  final String title;
  final String titleEn;
  final String subtitle;
  final String description;
  final String? descriptionAm;
  final IconData icon;
  final LinearGradient gradient;
  final String illustration;

  OnboardingPage({
    required this.title,
    required this.titleEn,
    required this.subtitle,
    required this.description,
    this.descriptionAm,
    required this.icon,
    required this.gradient,
    required this.illustration,
  });
}

// Custom painter for Ethiopian border patterns
class EthiopianBorderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.1)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    // Top border pattern
    for (int i = 0; i < 10; i++) {
      final x = (size.width / 10) * i;
      canvas.drawLine(
        Offset(x, 0),
        Offset(x + 20, 20),
        paint,
      );
    }

    // Bottom border pattern
    for (int i = 0; i < 10; i++) {
      final x = (size.width / 10) * i;
      canvas.drawLine(
        Offset(x, size.height),
        Offset(x + 20, size.height - 20),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Custom painter for radiant lines
class RadiantLinesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.6)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    for (int i = 0; i < 12; i++) {
      final angle = (i * 30) * (math.pi / 180);
      final start = Offset(
        center.dx + (radius * 0.6) * math.cos(angle),
        center.dy + (radius * 0.6) * math.sin(angle),
      );
      final end = Offset(
        center.dx + (radius * 0.9) * math.cos(angle),
        center.dy + (radius * 0.9) * math.sin(angle),
      );

      canvas.drawLine(start, end, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
