import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/pregnancy_provider.dart';
import '../utils/theme.dart';
import '../widgets/pregnancy_progress_card.dart';
import '../widgets/quick_action_card.dart';
import '../widgets/health_tip_card.dart';
import '../widgets/health_status_card.dart';
import '../services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  String _userName = '';
  String _userType = '';

  @override
  void initState() {
    super.initState();
    _loadUserData();

    // Refresh user data when the screen becomes active
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshUserData();
    });
  }

  Future<void> _loadUserData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final apiService = ApiService();

      // Load local data first
      setState(() {
        _userName = prefs.getString('user_name') ?? 'User';
        _userType = prefs.getString('user_type') ?? 'pregnant_woman';
      });

      // Always try to refresh user profile data from backend
      try {
        final profileData = await apiService.getMyProfile();
        if (profileData != null && profileData['fullName'] != null) {
          setState(() {
            _userName = profileData['fullName'];
          });
          await prefs.setString('user_name', _userName);
        }
      } catch (profileError) {
        print('Failed to load user profile: $profileError');
      }

      // Check if user has completed onboarding
      final hasMaternalProfile = prefs.getBool('has_maternal_profile') ?? false;

      if (hasMaternalProfile) {
        // Load data from backend if user has completed onboarding
        try {
          final maternalProfile = await apiService.getMaternalProfile();

          if (maternalProfile != null) {
            // Update pregnancy provider with backend data
            final pregnancyProvider =
                Provider.of<PregnancyProvider>(context, listen: false);
            final profileName =
                maternalProfile['user']?['profile']?['fullName'] ?? _userName;
            pregnancyProvider.setMotherName(profileName);

            if (maternalProfile['dueDate'] != null) {
              pregnancyProvider
                  .setDueDate(DateTime.parse(maternalProfile['dueDate']));
            }

            // Update local state with backend data
            setState(() {
              _userName = profileName;
              _userType = maternalProfile['userType'] ?? _userType;
            });

            // Save updated data to local storage
            await prefs.setString('user_name', _userName);
            await prefs.setString('user_type', _userType);
          }
        } catch (e) {
          print('Failed to load backend data: $e');
          // Continue with local data if backend fails
        }
      } else {
        // Try to check if user has maternal profile
        try {
          final hasMaternalProfile = await apiService.hasMaternalProfile();
          if (hasMaternalProfile) {
            await prefs.setBool('has_maternal_profile', true);
            final maternalProfile = await apiService.getMaternalProfile();
            if (maternalProfile != null) {
              setState(() {
                _userType = maternalProfile['userType'] ?? _userType;
              });
              await prefs.setString('user_type', _userType);
            }
          }
        } catch (e) {
          print('Failed to check maternal profile: $e');
        }
      }
    } catch (e) {
      print('Error loading user data: $e');
      // Set fallback values
      setState(() {
        _userName = 'User';
        _userType = 'pregnant_woman';
      });
    }
  }

  Future<void> _refreshUserData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final apiService = ApiService();

      // Check if user is logged in
      final isLoggedIn = prefs.getBool('is_logged_in') ?? false;
      if (!isLoggedIn) return;

      // Try to refresh user profile data
      try {
        final profileData = await apiService.getMyProfile();
        if (profileData != null && profileData['fullName'] != null) {
          await prefs.setString('user_name', profileData['fullName']);
          setState(() {
            _userName = profileData['fullName'];
          });
        }
      } catch (profileError) {
        print('Failed to refresh user profile: $profileError');
      }

      // Check and update maternal profile status
      try {
        final hasMaternalProfile = await apiService.hasMaternalProfile();
        await prefs.setBool('has_maternal_profile', hasMaternalProfile);

        if (hasMaternalProfile) {
          final maternalProfile = await apiService.getMaternalProfile();
          if (maternalProfile != null) {
            await prefs.setString(
                'user_type', maternalProfile['userType'] ?? 'pregnant_woman');
            setState(() {
              _userType = maternalProfile['userType'] ?? 'pregnant_woman';
            });
          }
        }
      } catch (maternalError) {
        print('Failed to refresh maternal profile: $maternalError');
      }
    } catch (e) {
      print('Error refreshing user data: $e');
    }
  }

  final List<Widget> _screens = [
    const HomeTab(),
    const SymptomTab(),
    const HealthTab(),
    const CommunityTab(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.softCream,
      body: _screens[_selectedIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: (index) {
            setState(() {
              _selectedIndex = index;
            });
          },
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: AppTheme.deepViolet,
          unselectedItemColor: Colors.grey,
          selectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.medical_services),
              label: 'Symptoms',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.health_and_safety),
              label: 'Health',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.people),
              label: 'Community',
            ),
          ],
        ),
      ),
    );
  }
}

class HomeTab extends StatefulWidget {
  const HomeTab({Key? key}) : super(key: key);

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  String _userName = '';
  String _userType = '';

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      setState(() {
        _userName = prefs.getString('user_name') ?? 'User';
        _userType = prefs.getString('user_type') ?? 'pregnant_woman';
      });
    } catch (e) {
      print('Error loading user data in HomeTab: $e');
      setState(() {
        _userName = 'User';
        _userType = 'pregnant_woman';
      });
    }
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Good Morning';
    } else if (hour < 17) {
      return 'Good Afternoon';
    } else {
      return 'Good Evening';
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with same design as onboarding
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _getGreeting(),
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _userName,
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.darkViolet,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _userType == 'pregnant_woman'
                              ? 'Expecting Mother'
                              : 'Community Health Worker',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Profile Picture
                  GestureDetector(
                    onTap: () => Navigator.pushNamed(context, '/profile'),
                    child: Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: AppTheme.deepViolet,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: const Icon(
                        Icons.person,
                        color: Colors.white,
                        size: 32,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Health Status Overview
            const HealthStatusCard(),

            const SizedBox(height: 24),

            // Pregnancy Progress (only for pregnant women)
            if (_userType == 'pregnant_woman') ...[
              const PregnancyProgressCard(),
              const SizedBox(height: 24),
            ],

            // Quick Actions Section
            const Text(
              'Quick Actions',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppTheme.darkViolet,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Access essential health tools and features',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),

            const SizedBox(height: 20),

            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 15,
              mainAxisSpacing: 15,
              childAspectRatio: 1.0,
              children: [
                QuickActionCard(
                  title: 'Symptom Checker',
                  icon: Icons.medical_services,
                  onTap: () => Navigator.pushNamed(context, '/symptom-checker'),
                ),
                QuickActionCard(
                  title: 'Voice Assistant',
                  icon: Icons.mic,
                  onTap: () => Navigator.pushNamed(context, '/voice-assistant'),
                ),
                QuickActionCard(
                  title: 'Emergency',
                  icon: Icons.emergency,
                  onTap: () => Navigator.pushNamed(context, '/emergency'),
                ),
                QuickActionCard(
                  title: 'Health Records',
                  icon: Icons.folder_shared,
                  onTap: () => Navigator.pushNamed(context, '/health-passport'),
                ),
              ],
            ),

            const SizedBox(height: 30),

            // Today's Health Tip
            const Text(
              'Today\'s Health Tip',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppTheme.darkViolet,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Daily insights for your maternal health journey',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),

            const SizedBox(height: 20),

            const HealthTipCard(),
          ],
        ),
      ),
    );
  }
}

class SymptomTab extends StatelessWidget {
  const SymptomTab({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            const Text(
              'Symptom Checker',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: AppTheme.darkViolet,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Check your symptoms with our AI-powered assistant',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),

            const SizedBox(height: 40),

            // Main content card
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        color: AppTheme.deepViolet,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Icon(
                        Icons.medical_services,
                        size: 60,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 30),
                    const Text(
                      'AI Health Assessment',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.darkViolet,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Describe your symptoms and get instant health insights powered by medical AI',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[600],
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 40),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () =>
                            Navigator.pushNamed(context, '/symptom-checker'),
                        child: const Text('Start Symptom Check'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class HealthTab extends StatelessWidget {
  const HealthTab({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            const Text(
              'Health Monitoring',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: AppTheme.darkViolet,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Track your health metrics and get personalized insights',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),

            const SizedBox(height: 40),

            // Main content card
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        color: AppTheme.richGold,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Icon(
                        Icons.health_and_safety,
                        size: 60,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 30),
                    const Text(
                      'Health Dashboard',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.darkViolet,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Monitor your vital signs, track medications, and view your complete health history',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[600],
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 40),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () =>
                            Navigator.pushNamed(context, '/health-passport'),
                        child: const Text('View Health Records'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CommunityTab extends StatelessWidget {
  const CommunityTab({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            const Text(
              'Community Support',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: AppTheme.darkViolet,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Connect with other mothers and health workers',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),

            const SizedBox(height: 40),

            // Main content card
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        color: AppTheme.successGreen,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Icon(
                        Icons.people,
                        size: 60,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 30),
                    const Text(
                      'Maternal Community',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.darkViolet,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Join a supportive community of mothers, share experiences, and get advice from healthcare professionals',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[600],
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 40),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () =>
                            Navigator.pushNamed(context, '/community'),
                        child: const Text('Join Community'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
