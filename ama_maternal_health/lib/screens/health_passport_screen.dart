import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/theme.dart';
import '../models/user_profile.dart';
import '../services/health_passport_service.dart';
import '../services/api_service.dart';
import '../widgets/qr_code_dialog.dart';
import 'package:share_plus/share_plus.dart';

class HealthPassportScreen extends StatefulWidget {
  const HealthPassportScreen({Key? key}) : super(key: key);

  @override
  State<HealthPassportScreen> createState() => _HealthPassportScreenState();
}

class _HealthPassportScreenState extends State<HealthPassportScreen> {
  UserProfile? _userProfile;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final apiService = ApiService();

      // Try to load from maternal profile first
      try {
        final hasMaternalProfile = await apiService.hasMaternalProfile();
        if (hasMaternalProfile) {
          final maternalProfile = await apiService.getMaternalProfile();
          if (maternalProfile != null) {
            // Create UserProfile from maternal profile data
            final profile = UserProfile(
              id: maternalProfile['id'] ?? 'user_001',
              name: maternalProfile['user']?['profile']?['fullName'] ??
                  prefs.getString('user_name') ??
                  'User',
              userType: maternalProfile['userType'] ?? 'pregnant_woman',
              age: maternalProfile['age'] ?? 0,
              weight: maternalProfile['weight']?.toDouble() ?? 0.0,
              systolicBP: maternalProfile['systolicBP'] ?? 0,
              diastolicBP: maternalProfile['diastolicBP'] ?? 0,
              healthIssues: maternalProfile['healthIssues'] != null
                  ? maternalProfile['healthIssues']
                      .split(',')
                      .map((e) => e.trim())
                      .where((e) => e.isNotEmpty)
                      .toList()
                  : ['None'],
              emergencyContact:
                  maternalProfile['emergencyContact'] ?? 'Not provided',
              location: maternalProfile['location'] ?? 'Not provided',
              dueDate: maternalProfile['dueDate'] != null
                  ? DateTime.parse(maternalProfile['dueDate'])
                  : DateTime.now().add(const Duration(days: 280)),
              currentWeek: maternalProfile['currentWeek'] ?? 0,
              createdAt: maternalProfile['createdAt'] != null
                  ? DateTime.parse(maternalProfile['createdAt'])
                  : DateTime.now(),
            );
            setState(() {
              _userProfile = profile;
              _isLoading = false;
            });
            return;
          }
        }
      } catch (e) {
        print('Failed to load maternal profile: $e');
      }

      // Fallback to local data
      final profile = UserProfile(
        id: 'user_001',
        name: prefs.getString('user_name') ?? 'User',
        userType: prefs.getString('user_type') ?? 'pregnant_woman',
        age: prefs.getInt('user_age') ?? 0,
        weight: prefs.getDouble('user_weight') ?? 0.0,
        systolicBP: prefs.getInt('systolic_bp') ?? 0,
        diastolicBP: prefs.getInt('diastolic_bp') ?? 0,
        healthIssues: prefs.getStringList('health_issues') ?? ['None'],
        emergencyContact:
            prefs.getString('emergency_contact') ?? 'Not provided',
        location: prefs.getString('location') ?? 'Not provided',
        dueDate: DateTime.now().add(const Duration(days: 280)),
        currentWeek: 0,
        createdAt: DateTime.now(),
      );

      setState(() {
        _userProfile = profile;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading user profile: $e');
      // Create a default profile
      final profile = UserProfile(
        id: 'user_001',
        name: 'User',
        userType: 'pregnant_woman',
        age: 0,
        weight: 0.0,
        systolicBP: 0,
        diastolicBP: 0,
        healthIssues: ['None'],
        emergencyContact: 'Not provided',
        location: 'Not provided',
        dueDate: DateTime.now().add(const Duration(days: 280)),
        currentWeek: 0,
        createdAt: DateTime.now(),
      );
      setState(() {
        _userProfile = profile;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Show loading screen while data is being loaded
    if (_isLoading) {
      return Scaffold(
        backgroundColor: AppTheme.softCream,
        appBar: AppBar(
          title: const Text('Health Passport'),
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppTheme.darkViolet),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: const Center(
          child: CircularProgressIndicator(
            color: AppTheme.darkViolet,
          ),
        ),
      );
    }

    // Show error screen if user profile is null
    if (_userProfile == null) {
      return Scaffold(
        backgroundColor: AppTheme.softCream,
        appBar: AppBar(
          title: const Text('Health Passport'),
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppTheme.darkViolet),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                size: 64,
                color: AppTheme.darkViolet,
              ),
              const SizedBox(height: 16),
              const Text(
                'Failed to load user profile',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.darkViolet,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Please try again later',
                style: TextStyle(
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => _loadUserProfile(),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Health Passport'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.darkViolet),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            onPressed: () async {
              try {
                await HealthPassportService.sharePassportAsFile(_userProfile!);
              } catch (e) {
                // Show a more user-friendly error message
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text(
                        'Sharing not available on this platform. Try using the Share button below.'),
                    backgroundColor: AppTheme.warmGold,
                    duration: const Duration(seconds: 3),
                  ),
                );
              }
            },
            icon: const Icon(Icons.share),
            tooltip: 'Share Health Passport',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Card
            Container(
              padding: const EdgeInsets.all(25),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppTheme.accentPurple, AppTheme.primaryTeal],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.badge, color: Colors.white, size: 30),
                      SizedBox(width: 15),
                      Text(
                        'Digital Health Passport',
                        style: TextStyle(
                          fontSize: 18, // Reduced from 22
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),
                  Text(
                    'Your complete maternal health record',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white.withOpacity(0.9),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // Personal Information
            _buildSection(
              title: 'Personal Information',
              icon: Icons.person,
              children: [
                _buildInfoRow('Name', _userProfile!.name),
                _buildInfoRow('Age', '${_userProfile!.age} years'),
                _buildInfoRow('Blood Type', 'O+'),
                _buildInfoRow(
                    'Emergency Contact', _userProfile!.emergencyContact),
                _buildInfoRow('Location', _userProfile!.location),
              ],
            ),

            const SizedBox(height: 20),

            // Pregnancy Information
            _buildSection(
              title: 'Current Pregnancy',
              icon: Icons.baby_changing_station,
              children: [
                _buildInfoRow('Due Date', _formatDate(_userProfile!.dueDate)),
                _buildInfoRow(
                    'Current Week', '${_userProfile!.currentWeek} weeks'),
                _buildInfoRow(
                    'Trimester', _getTrimester(_userProfile!.currentWeek)),
                _buildInfoRow(
                    'Last ANC Visit',
                    _formatDate(
                        DateTime.now().subtract(const Duration(days: 7)))),
              ],
            ),

            const SizedBox(height: 20),

            // Medical History
            _buildSection(
              title: 'Medical History',
              icon: Icons.medical_services,
              children: [
                _buildInfoRow('Previous Pregnancies', '1'),
                _buildInfoRow('Allergies', 'None known'),
                _buildInfoRow(
                    'Chronic Conditions',
                    _userProfile!.healthIssues.isEmpty
                        ? 'None'
                        : _userProfile!.healthIssues.join(', ')),
                _buildInfoRow('Current Medications', 'Prenatal vitamins'),
                _buildInfoRow('Blood Pressure',
                    '${_userProfile!.systolicBP}/${_userProfile!.diastolicBP} mmHg'),
                _buildInfoRow('Weight', '${_userProfile!.weight} kg'),
              ],
            ),

            const SizedBox(height: 20),

            // Recent Assessments
            _buildSection(
              title: 'Recent Health Assessments',
              icon: Icons.assessment,
              children: [
                _buildAssessmentRow('Symptom Check', 'Low Risk', 'Today',
                    AppTheme.successGreen),
                _buildAssessmentRow(
                    'Blood Pressure',
                    _userProfile!.bpStatus,
                    _formatDate(
                        DateTime.now().subtract(const Duration(days: 7))),
                    _getStatusColor(_userProfile!.bpStatus)),
                _buildAssessmentRow(
                    'Weight Gain',
                    'On Track',
                    _formatDate(
                        DateTime.now().subtract(const Duration(days: 7))),
                    AppTheme.successGreen),
                _buildAssessmentRow('Risk Level', _userProfile!.riskLevel,
                    'Current', _getRiskColor(_userProfile!.riskLevel)),
              ],
            ),

            const SizedBox(height: 30),

            // Export Options
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      // Show QR code dialog
                      QRCodeDialog.showQRCodeDialog(context, _userProfile!);
                    },
                    icon: const Icon(Icons.qr_code),
                    label: const Text('QR Code'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryTeal,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                    ),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      // Share as text
                      try {
                        await HealthPassportService.sharePassport(
                            _userProfile!);
                      } catch (e) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: const Text(
                                'Sharing not available. Please try again later.'),
                            backgroundColor: AppTheme.warmGold,
                            duration: const Duration(seconds: 3),
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.share),
                    label: const Text('Share'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryGold,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppTheme.primaryTeal),
              const SizedBox(width: 10),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.darkTeal,
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          ...children,
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                color: AppTheme.darkTeal,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAssessmentRow(
      String label, String value, String date, Color statusColor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                value,
                style: TextStyle(
                  fontSize: 12,
                  color: statusColor,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            date,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  // Helper methods
  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  String _getTrimester(int week) {
    if (week <= 12) return 'First';
    if (week <= 26) return 'Second';
    return 'Third';
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'normal':
        return AppTheme.successGreen;
      case 'high':
        return AppTheme.dangerRed;
      case 'low':
        return AppTheme.warmGold;
      default:
        return AppTheme.primaryTeal;
    }
  }

  Color _getRiskColor(String riskLevel) {
    switch (riskLevel.toLowerCase()) {
      case 'low':
        return AppTheme.successGreen;
      case 'medium':
        return AppTheme.warmGold;
      case 'high':
        return AppTheme.dangerRed;
      default:
        return AppTheme.primaryTeal;
    }
  }
}
