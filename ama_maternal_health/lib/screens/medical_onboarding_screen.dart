import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/theme.dart';
import '../models/user_profile.dart';
import '../providers/pregnancy_provider.dart';
import '../services/api_service.dart';
import 'package:provider/provider.dart';

class MedicalOnboardingScreen extends StatefulWidget {
  const MedicalOnboardingScreen({Key? key}) : super(key: key);

  @override
  State<MedicalOnboardingScreen> createState() =>
      _MedicalOnboardingScreenState();
}

class _MedicalOnboardingScreenState extends State<MedicalOnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentStep = 0;
  final int _totalSteps = 5; // Reduced to 5 steps (removed account creation)

  // Form data
  final _formKey = GlobalKey<FormState>();
  String _userType = 'pregnant_woman'; // pregnant_woman or chw
  String _name = '';
  String _email = '';
  DateTime? _lastPeriodDate;
  DateTime? _conceptionDate;
  int _age = 0;
  double _weight = 0;
  int _systolicBP = 0;
  int _diastolicBP = 0;
  List<String> _healthIssues = [];
  String _emergencyContact = '';
  String _location = '';

  @override
  void initState() {
    super.initState();
    _loadUserEmail();
  }

  Future<void> _loadUserEmail() async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString('user_email');
    if (email != null) {
      setState(() {
        _email = email;
      });
    }
  }

  // Health issues options
  final List<String> _healthIssueOptions = [
    'Anemia',
    'Diabetes',
    'High Blood Pressure',
    'Heart Disease',
    'Asthma',
    'Epilepsy',
    'HIV/AIDS',
    'Malaria',
    'Tuberculosis',
    'Previous Pregnancy Complications',
    'Other',
  ];

  void _nextStep() {
    FocusScope.of(context).unfocus();
    if (_currentStep < _totalSteps - 1) {
      setState(() {
        _currentStep++;
      });
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _previousStep() {
    FocusScope.of(context).unfocus();
    if (_currentStep > 0) {
      setState(() {
        _currentStep--;
      });
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  Future<void> _completeOnboarding() async {
    print('Complete button pressed'); // DEBUG
    if (_formKey.currentState!.validate()) {
      print('Form is valid, proceeding to save and navigate'); // DEBUG

      try {
        final apiService = ApiService();

        // Calculate due date
        DateTime dueDate;
        if (_lastPeriodDate != null) {
          dueDate = _lastPeriodDate!.add(const Duration(days: 280));
        } else if (_conceptionDate != null) {
          dueDate = _conceptionDate!.add(const Duration(days: 266));
        } else {
          // Default due date (40 weeks from now)
          dueDate = DateTime.now().add(const Duration(days: 280));
        }

        // Calculate current week
        final now = DateTime.now();
        final pregnancyStart = dueDate.subtract(const Duration(days: 280));
        final daysSinceStart = now.difference(pregnancyStart).inDays;
        final currentWeek = (daysSinceStart / 7).floor().clamp(0, 40);

        // Prepare profile data for API
        final profileData = {
          'userType': _userType,
          'age': _age,
          'weight': _weight,
          'systolicBP': _systolicBP,
          'diastolicBP': _diastolicBP,
          'healthIssues': _healthIssues,
          'emergencyContact': _emergencyContact,
          'location': _location,
          'lastPeriodDate': _lastPeriodDate?.toIso8601String(),
          'conceptionDate': _conceptionDate?.toIso8601String(),
          'dueDate': dueDate.toIso8601String(),
          'currentWeek': currentWeek,
        };

        // Create maternal profile via API
        await apiService.createMaternalProfile(profileData);

        // Save local data
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user_type', _userType);
        await prefs.setString('user_name', _name);
        await prefs.setInt('user_age', _age);
        await prefs.setDouble('user_weight', _weight);
        await prefs.setInt('systolic_bp', _systolicBP);
        await prefs.setInt('diastolic_bp', _diastolicBP);
        await prefs.setStringList('health_issues', _healthIssues);
        await prefs.setString('emergency_contact', _emergencyContact);
        await prefs.setString('location', _location);

        if (_lastPeriodDate != null) {
          await prefs.setString(
              'last_period_date', _lastPeriodDate!.toIso8601String());
        }
        if (_conceptionDate != null) {
          await prefs.setString(
              'conception_date', _conceptionDate!.toIso8601String());
        }

        await prefs.setBool('has_completed_onboarding', true);
        await prefs.setBool('is_logged_in', true);
        await prefs.setString('user_email', _email);

        // Update pregnancy provider
        if (mounted) {
          final pregnancyProvider =
              Provider.of<PregnancyProvider>(context, listen: false);
          pregnancyProvider.setMotherName(_name);
          pregnancyProvider.setDueDate(dueDate);

          Navigator.pushReplacementNamed(context, '/home');
          print('Navigated to /home'); // DEBUG
        }
      } catch (e) {
        print('Error completing onboarding: $e'); // DEBUG
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to complete onboarding: ${e.toString()}'),
              backgroundColor: AppTheme.dangerRed,
            ),
          );
        }
      }
    } else {
      print('Form is NOT valid!'); // DEBUG
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Please fill all required fields correctly.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.softCream,
      body: SafeArea(
        child: Column(
          children: [
            // Progress indicator
            Container(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Account Setup',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.darkViolet,
                        ),
                      ),
                      Text(
                        '${_currentStep + 1}/$_totalSteps',
                        style: const TextStyle(
                          fontSize: 16,
                          color: AppTheme.deepViolet,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  LinearProgressIndicator(
                    value: (_currentStep + 1) / _totalSteps,
                    backgroundColor: AppTheme.richGold.withOpacity(0.3),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                        AppTheme.deepViolet),
                  ),
                ],
              ),
            ),

            // Content
            Expanded(
              child: Form(
                key: _formKey,
                child: PageView(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _buildUserTypeStep(),
                    _buildPersonalInfoStep(),
                    _buildPregnancyDateStep(),
                    _buildHealthMetricsStep(),
                    _buildHealthIssuesStep(),
                  ],
                ),
              ),
            ),

            // Navigation buttons
            Container(
              padding: const EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (_currentStep > 0)
                    TextButton(
                      onPressed: _previousStep,
                      child: const Text(
                        'Previous',
                        style: TextStyle(
                          color: AppTheme.deepViolet,
                          fontSize: 16,
                        ),
                      ),
                    )
                  else
                    const SizedBox(),
                  ElevatedButton(
                    onPressed: _currentStep == _totalSteps - 1
                        ? _completeOnboarding
                        : _nextStep,
                    child: Text(
                      _currentStep == _totalSteps - 1 ? 'Complete' : 'Next',
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUserTypeStep() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Who will be using this app?',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: AppTheme.darkViolet,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'This helps us customize the experience for you.',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 40),
          _buildUserTypeCard(
            'pregnant_woman',
            'Pregnant Woman',
            'I am expecting a baby',
            Icons.pregnant_woman,
          ),
          const SizedBox(height: 20),
          _buildUserTypeCard(
            'chw',
            'Community Health Worker',
            'I help pregnant women in my community',
            Icons.medical_services,
          ),
        ],
      ),
    );
  }

  Widget _buildUserTypeCard(
      String value, String title, String subtitle, IconData icon) {
    final isSelected = _userType == value;

    return GestureDetector(
      onTap: () {
        setState(() {
          _userType = value;
        });
      },
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.deepViolet : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color:
                isSelected ? AppTheme.deepViolet : Colors.grey.withOpacity(0.3),
            width: 2,
          ),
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
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: isSelected ? Colors.white : AppTheme.deepViolet,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: isSelected ? AppTheme.deepViolet : Colors.white,
                size: 32,
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: isSelected ? Colors.white : AppTheme.darkViolet,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 16,
                      color: isSelected
                          ? Colors.white.withOpacity(0.8)
                          : Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }



  Widget _buildPersonalInfoStep() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Personal Information',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: AppTheme.darkViolet,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Please provide your basic information.',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 40),

            // Name
            TextFormField(
              decoration: const InputDecoration(
                labelText: 'Full Name',
                hintText: 'Enter your full name',
                prefixIcon: Icon(Icons.person),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your name';
                }
                return null;
              },
              onChanged: (value) {
                _name = value;
              },
            ),

            const SizedBox(height: 20),

            // Age
            TextFormField(
              decoration: const InputDecoration(
                labelText: 'Age',
                hintText: 'Enter your age',
                prefixIcon: Icon(Icons.calendar_today),
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your age';
                }
                final age = int.tryParse(value);
                if (age == null || age < 15 || age > 50) {
                  return 'Please enter a valid age (15-50)';
                }
                return null;
              },
              onChanged: (value) {
                _age = int.tryParse(value) ?? 0;
              },
            ),

            const SizedBox(height: 20),

            // Emergency Contact
            TextFormField(
              decoration: const InputDecoration(
                labelText: 'Emergency Contact',
                hintText: 'Phone number of emergency contact',
                prefixIcon: Icon(Icons.phone),
              ),
              keyboardType: TextInputType.phone,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter an emergency contact';
                }
                return null;
              },
              onChanged: (value) {
                _emergencyContact = value;
              },
            ),

            const SizedBox(height: 20),

            // Location
            TextFormField(
              decoration: const InputDecoration(
                labelText: 'Location',
                hintText: 'City, Region',
                prefixIcon: Icon(Icons.location_on),
              ),
              onChanged: (value) {
                _location = value;
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPregnancyDateStep() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Pregnancy Information',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: AppTheme.darkViolet,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Help us calculate your due date and current pregnancy week.',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 40),

          // Last Period Date
          Card(
            child: ListTile(
              leading:
                  const Icon(Icons.calendar_today, color: AppTheme.deepViolet),
              title: const Text('Last Period Date'),
              subtitle: Text(
                _lastPeriodDate != null
                    ? '${_lastPeriodDate!.day}/${_lastPeriodDate!.month}/${_lastPeriodDate!.year}'
                    : 'Tap to select date',
              ),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate:
                      DateTime.now().subtract(const Duration(days: 30)),
                  firstDate: DateTime.now().subtract(const Duration(days: 300)),
                  lastDate: DateTime.now(),
                );
                if (date != null) {
                  setState(() {
                    _lastPeriodDate = date;
                    _conceptionDate = null; // Clear conception date
                  });
                }
              },
            ),
          ),

          const SizedBox(height: 20),

          const Center(
            child: Text(
              'OR',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppTheme.deepViolet,
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Conception Date
          Card(
            child: ListTile(
              leading: const Icon(Icons.favorite, color: AppTheme.richGold),
              title: const Text('Estimated Conception Date'),
              subtitle: Text(
                _conceptionDate != null
                    ? '${_conceptionDate!.day}/${_conceptionDate!.month}/${_conceptionDate!.year}'
                    : 'Tap to select date',
              ),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate:
                      DateTime.now().subtract(const Duration(days: 14)),
                  firstDate: DateTime.now().subtract(const Duration(days: 280)),
                  lastDate: DateTime.now(),
                );
                if (date != null) {
                  setState(() {
                    _conceptionDate = date;
                    _lastPeriodDate = null; // Clear last period date
                  });
                }
              },
            ),
          ),

          const SizedBox(height: 30),

          if (_lastPeriodDate != null || _conceptionDate != null)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.richGold.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.richGold.withOpacity(0.3)),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.info_outline,
                    color: AppTheme.deepViolet,
                    size: 32,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Based on your date, we\'ll calculate your current pregnancy week and due date.',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppTheme.deepViolet.withOpacity(0.8),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildHealthMetricsStep() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Health Metrics',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: AppTheme.darkViolet,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'These help us monitor your health better. (Optional but recommended)',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 40),

            // Weight
            TextFormField(
              decoration: const InputDecoration(
                labelText: 'Weight (kg)',
                hintText: 'Enter your current weight',
                prefixIcon: Icon(Icons.monitor_weight),
              ),
              keyboardType: TextInputType.number,
              onChanged: (value) {
                _weight = double.tryParse(value) ?? 0;
              },
            ),

            const SizedBox(height: 20),

            // Blood Pressure
            const Text(
              'Blood Pressure (if available)',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppTheme.darkViolet,
              ),
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    decoration: const InputDecoration(
                      labelText: 'Systolic',
                      hintText: '120',
                      prefixIcon: Icon(Icons.favorite),
                    ),
                    keyboardType: TextInputType.number,
                    onChanged: (value) {
                      _systolicBP = int.tryParse(value) ?? 0;
                    },
                  ),
                ),
                const SizedBox(width: 16),
                const Text(
                  '/',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.deepViolet,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    decoration: const InputDecoration(
                      labelText: 'Diastolic',
                      hintText: '80',
                      prefixIcon: Icon(Icons.favorite),
                    ),
                    keyboardType: TextInputType.number,
                    onChanged: (value) {
                      _diastolicBP = int.tryParse(value) ?? 0;
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 30),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.infoBlue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.infoBlue.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.info_outline,
                    color: AppTheme.infoBlue,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Normal blood pressure: 120/80 mmHg or lower',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppTheme.infoBlue.withOpacity(0.8),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHealthIssuesStep() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Existing Health Issues',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: AppTheme.darkViolet,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Select any health conditions you have. This helps us provide better care.',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 30),
          Expanded(
            child: ListView.builder(
              itemCount: _healthIssueOptions.length,
              itemBuilder: (context, index) {
                final issue = _healthIssueOptions[index];
                final isSelected = _healthIssues.contains(issue);

                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: CheckboxListTile(
                    value: isSelected,
                    onChanged: (value) {
                      setState(() {
                        if (value == true) {
                          _healthIssues.add(issue);
                        } else {
                          _healthIssues.remove(issue);
                        }
                      });
                    },
                    title: Text(
                      issue,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    activeColor: AppTheme.deepViolet,
                    checkColor: Colors.white,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 20),
          if (_healthIssues.isEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.successGreen.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border:
                    Border.all(color: AppTheme.successGreen.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle_outline,
                    color: AppTheme.successGreen,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'No health issues selected - that\'s great!',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppTheme.successGreen,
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
}
