import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/pregnancy_provider.dart';
import '../utils/theme.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  DateTime? _selectedDueDate;

  // Onboarding data
  String _userType = '';
  int _age = 0;
  double _weight = 0;
  int _systolicBP = 0;
  int _diastolicBP = 0;
  List<String> _healthIssues = [];
  String _emergencyContact = '';
  String _location = '';
  DateTime? _lastPeriodDate;
  DateTime? _conceptionDate;
  bool _isEditMode = false;

  @override
  void initState() {
    super.initState();
    _loadOnboardingData();
    final pregnancyProvider =
        Provider.of<PregnancyProvider>(context, listen: false);
    _nameController.text = pregnancyProvider.motherName;
    _selectedDueDate = pregnancyProvider.dueDate;
  }

  Future<void> _loadOnboardingData() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      _userType = prefs.getString('user_type') ?? '';
      _age = prefs.getInt('user_age') ?? 0;
      _weight = prefs.getDouble('user_weight') ?? 0;
      _systolicBP = prefs.getInt('systolic_bp') ?? 0;
      _diastolicBP = prefs.getInt('diastolic_bp') ?? 0;
      _healthIssues = prefs.getStringList('health_issues') ?? [];
      _emergencyContact = prefs.getString('emergency_contact') ?? '';
      _location = prefs.getString('location') ?? '';

      final lastPeriodDateStr = prefs.getString('last_period_date');
      if (lastPeriodDateStr != null) {
        _lastPeriodDate = DateTime.tryParse(lastPeriodDateStr);
      }

      final conceptionDateStr = prefs.getString('conception_date');
      if (conceptionDateStr != null) {
        _conceptionDate = DateTime.tryParse(conceptionDateStr);
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () => _refreshProfileData(),
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh Profile',
          ),
          IconButton(
            onPressed: () => _toggleEditMode(),
            icon: Icon(_isEditMode ? Icons.save : Icons.edit),
            tooltip: _isEditMode ? 'Save Changes' : 'Edit Profile',
          ),
          IconButton(
            onPressed: () => Navigator.pushNamed(context, '/settings'),
            icon: const Icon(Icons.settings),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Profile Header
            Container(
              padding: const EdgeInsets.all(25),
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.person,
                      size: 40,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Consumer<PregnancyProvider>(
                          builder: (context, pregnancyProvider, child) {
                            return Text(
                              pregnancyProvider.motherName,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 5),
                        Text(
                          _userType == 'pregnant_woman'
                              ? 'Expecting Mother'
                              : 'Community Health Worker',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.white.withOpacity(0.9),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // Information Note
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: AppTheme.infoBlue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppTheme.infoBlue.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: AppTheme.infoBlue, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'This is your complete profile information from the onboarding process. Use the edit button to make changes.',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppTheme.infoBlue,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // Personal Information
            const Text(
              'Personal Information',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppTheme.darkTeal,
              ),
            ),

            const SizedBox(height: 20),

            _buildInfoCard(
              title: 'Basic Information',
              children: [
                _buildInfoRow(
                    'Full Name',
                    _nameController.text.isNotEmpty
                        ? _nameController.text
                        : 'Not set',
                    Icons.person),
                const SizedBox(height: 15),
                _buildInfoRow(
                    'Age', _age > 0 ? '$_age years' : 'Not set', Icons.cake),
                const SizedBox(height: 15),
                _buildInfoRow(
                    'Weight',
                    _weight > 0
                        ? '${_weight.toStringAsFixed(1)} kg'
                        : 'Not set',
                    Icons.monitor_weight),
                const SizedBox(height: 15),
                _buildInfoRow(
                    'Location',
                    _location.isNotEmpty ? _location : 'Not set',
                    Icons.location_on),
              ],
            ),

            const SizedBox(height: 20),

            // Health Information
            _buildInfoCard(
              title: 'Health Information',
              children: [
                _buildInfoRow(
                    'Blood Pressure',
                    _systolicBP > 0 && _diastolicBP > 0
                        ? '$_systolicBP/$_diastolicBP mmHg'
                        : 'Not set',
                    Icons.favorite),
                const SizedBox(height: 15),
                _buildInfoRow(
                    'Health Issues',
                    _healthIssues.isNotEmpty
                        ? _healthIssues.join(', ')
                        : 'None reported',
                    Icons.medical_services),
              ],
            ),

            const SizedBox(height: 20),

            // Pregnancy Information
            _buildInfoCard(
              title: 'Pregnancy Information',
              children: [
                _buildInfoRow(
                    'Last Period Date',
                    _lastPeriodDate != null
                        ? '${_lastPeriodDate!.day}/${_lastPeriodDate!.month}/${_lastPeriodDate!.year}'
                        : 'Not set',
                    Icons.calendar_today),
                const SizedBox(height: 15),
                _buildInfoRow(
                    'Conception Date',
                    _conceptionDate != null
                        ? '${_conceptionDate!.day}/${_conceptionDate!.month}/${_conceptionDate!.year}'
                        : 'Not set',
                    Icons.calendar_month),
                const SizedBox(height: 15),
                _buildInfoRow(
                    'Due Date',
                    _selectedDueDate != null
                        ? '${_selectedDueDate!.day}/${_selectedDueDate!.month}/${_selectedDueDate!.year}'
                        : 'Not set',
                    Icons.event),
                const SizedBox(height: 15),
                Consumer<PregnancyProvider>(
                  builder: (context, pregnancyProvider, child) {
                    return _buildInfoRow(
                        'Current Week',
                        pregnancyProvider.currentWeek > 0
                            ? 'Week ${pregnancyProvider.currentWeek}'
                            : 'Not set',
                        Icons.timeline);
                  },
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Emergency Contact
            _buildInfoCard(
              title: 'Emergency Contact',
              children: [
                _buildInfoRow(
                    'Emergency Contact',
                    _emergencyContact.isNotEmpty
                        ? _emergencyContact
                        : 'Not set',
                    Icons.emergency),
              ],
            ),

            const SizedBox(height: 30),

            // Save Button - only show in edit mode
            if (_isEditMode) ...[
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => _saveProfile(),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text(
                    'Save Changes',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],

            // Logout Button
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => _handleLogout(),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.dangerRed,
                  side: const BorderSide(color: AppTheme.dangerRed),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text(
                  'Logout',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.primaryTeal, size: 20),
        const SizedBox(width: 15),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              if (_isEditMode && label == 'Full Name') ...[
                TextField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    hintText: 'Enter full name',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                ),
              ] else ...[
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.darkTeal,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInfoCard(
      {required String title, required List<Widget> children}) {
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
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppTheme.darkTeal,
            ),
          ),
          const SizedBox(height: 15),
          ...children,
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppTheme.primaryTeal),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppTheme.primaryTeal, width: 2),
        ),
      ),
    );
  }

  Future<void> _selectDueDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate:
          _selectedDueDate ?? DateTime.now().add(const Duration(days: 180)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppTheme.primaryTeal,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != _selectedDueDate) {
      setState(() {
        _selectedDueDate = picked;
      });
    }
  }

  void _showWeekPicker(PregnancyProvider pregnancyProvider) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Select Current Week'),
          content: SizedBox(
            width: double.maxFinite,
            height: 300,
            child: ListView.builder(
              itemCount: 40,
              itemBuilder: (context, index) {
                final week = index + 1;
                return ListTile(
                  title: Text('Week $week'),
                  selected: week == pregnancyProvider.currentWeek,
                  onTap: () {
                    pregnancyProvider.updateWeek(week);
                    Navigator.pop(context);
                  },
                );
              },
            ),
          ),
        );
      },
    );
  }

  void _saveProfile() {
    final pregnancyProvider =
        Provider.of<PregnancyProvider>(context, listen: false);

    if (_nameController.text.isNotEmpty) {
      pregnancyProvider.setMotherName(_nameController.text);
    }

    if (_selectedDueDate != null) {
      pregnancyProvider.setDueDate(_selectedDueDate!);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Profile updated successfully!'),
        backgroundColor: AppTheme.successGreen,
      ),
    );
  }

  Future<void> _handleLogout() async {
    // Show confirmation dialog
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.dangerRed,
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (shouldLogout == true) {
      // Clear login state
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('is_logged_in', false);
      await prefs.remove('user_email');
      await prefs.remove('remember_me');
      await prefs.remove('user_password');

      // Add a small delay to ensure state is cleared before navigation
      await Future.delayed(const Duration(milliseconds: 100));

      if (mounted) {
        Navigator.pushReplacementNamed(context, '/login');
      }
    }
  }

  Future<void> _refreshProfileData() async {
    await _loadOnboardingData();
    final pregnancyProvider =
        Provider.of<PregnancyProvider>(context, listen: false);
    _nameController.text = pregnancyProvider.motherName;
    _selectedDueDate = pregnancyProvider.dueDate;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Profile data refreshed!'),
        backgroundColor: AppTheme.infoBlue,
      ),
    );
  }

  void _toggleEditMode() {
    setState(() {
      _isEditMode = !_isEditMode;
    });
  }
}
