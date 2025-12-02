import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'utils/theme.dart';
import 'providers/pregnancy_provider.dart';
import 'providers/health_provider.dart';
import 'providers/voice_provider.dart';
import 'providers/community_provider.dart';
import 'services/ai_voice_service.dart';
import 'services/audio_manager.dart';
import 'services/api_service.dart';
import 'screens/splash_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/home_screen.dart';
import 'screens/symptom_checker_screen.dart';
import 'screens/voice_assistant_screen.dart';
import 'screens/emergency_screen.dart';
import 'screens/pregnancy_journey_screen.dart';
import 'screens/health_passport_screen.dart';
import 'screens/community_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/medical_onboarding_screen.dart';
import 'screens/voice_test_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/email_verification_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Set system UI overlay style for Ethiopian theme
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  // Initialize AI and Audio services
  try {
    await AIVoiceService.initialize();
    await AudioManager.initialize();
    print('AI and Audio services initialized successfully');
  } catch (e) {
    print('Failed to initialize services: $e');
  }

  // Initialize API service and load stored authentication
  try {
    final apiService = ApiService();
    await apiService.loadStoredAuth();
    print('API service initialized successfully');
  } catch (e) {
    print('Failed to initialize API service: $e');
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => PregnancyProvider()),
        ChangeNotifierProvider(create: (_) => HealthProvider()),
        ChangeNotifierProvider(create: (_) => VoiceProvider()),
        ChangeNotifierProvider(create: (_) => CommunityProvider()),
      ],
      child: MaterialApp(
        title: 'Senay Med',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,

        // Localization support for Ethiopian languages
        supportedLocales: const [
          Locale('en', 'US'), // English
          Locale('am', 'ET'), // Amharic
          Locale('om', 'ET'), // Oromo
        ],

        // Routes
        initialRoute: '/splash',
        routes: {
          '/splash': (context) => const SplashScreen(),
          '/login': (context) => const LoginScreen(),
          '/register': (context) => const RegisterScreen(),
          '/email-verification': (context) =>
              const EmailVerificationScreen(userId: '', email: ''),
          '/onboarding': (context) => const MedicalOnboardingScreen(),
          '/home': (context) => const HomeScreen(),
          '/symptom-checker': (context) => const SymptomCheckerScreen(),
          '/voice-assistant': (context) => const VoiceAssistantScreen(),
          '/voice-test': (context) => const VoiceTestScreen(),
          '/emergency': (context) => const EmergencyScreen(),
          '/pregnancy-journey': (context) => const PregnancyJourneyScreen(),
          '/health-passport': (context) => const HealthPassportScreen(),
          '/community': (context) => const CommunityScreen(),
          '/profile': (context) => const ProfileScreen(),
          '/settings': (context) => const SettingsScreen(),
        },

        // Error handling
        builder: (context, child) {
          return MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaleFactor:
                  MediaQuery.of(context).textScaleFactor.clamp(0.8, 1.2),
            ),
            child: child!,
          );
        },
      ),
    );
  }
}

// Custom error widget for better user experience
class CustomErrorWidget extends StatelessWidget {
  final FlutterErrorDetails errorDetails;

  const CustomErrorWidget({
    Key? key,
    required this.errorDetails,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.softCream,
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.sunriseGradient,
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(30),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    gradient: AppTheme.goldenGradient,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.warmGold.withOpacity(0.3),
                        blurRadius: 20,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.error_outline,
                    color: AppTheme.deepViolet,
                    size: 50,
                  ),
                ),
                const SizedBox(height: 30),
                const Text(
                  'የቴክኒክ ችግር ተፈጥሯል',
                  style: TextStyle(
                    fontSize: 24,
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
                const Text(
                  'Technical Error Occurred',
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.white,
                    fontStyle: FontStyle.italic,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                Text(
                  'እባክዎ መተግበሪያውን እንደገና ይሞክሩ። ችግሩ ከቀጠለ የቴክኒክ ድጋፍ ያግኙ።',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white.withOpacity(0.9),
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 30),
                Container(
                  decoration: BoxDecoration(
                    gradient: AppTheme.motherlyGradient,
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.deepViolet.withOpacity(0.3),
                        blurRadius: 15,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: ElevatedButton(
                    onPressed: () {
                      // Restart the app
                      SystemNavigator.pop();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 40, vertical: 15),
                    ),
                    child: const Text(
                      'እንደገና ይሞክሩ',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
