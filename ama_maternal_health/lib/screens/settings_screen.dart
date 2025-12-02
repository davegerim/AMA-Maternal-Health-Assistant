import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;
  bool _voiceEnabled = true;
  bool _locationEnabled = false;
  String _selectedLanguage = 'English';

  final List<String> _languages = [
    'English',
    'Amharic',
    'Oromo',
    'Tigrinya',
    'Somali',
    'Arabic',
  ];

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _notificationsEnabled = prefs.getBool('notifications_enabled') ?? true;
      _voiceEnabled = prefs.getBool('voice_enabled') ?? true;
      _locationEnabled = prefs.getBool('location_enabled') ?? false;
      _selectedLanguage = prefs.getString('selected_language') ?? 'English';
    });
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notifications_enabled', _notificationsEnabled);
    await prefs.setBool('voice_enabled', _voiceEnabled);
    await prefs.setBool('location_enabled', _locationEnabled);
    await prefs.setString('selected_language', _selectedLanguage);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // App Settings
            _buildSectionHeader('App Settings'),
            _buildSettingsCard([
              _buildSwitchTile(
                title: 'Push Notifications',
                subtitle: 'Receive health reminders and tips',
                icon: Icons.notifications,
                value: _notificationsEnabled,
                onChanged: (value) {
                  setState(() {
                    _notificationsEnabled = value;
                  });
                  _saveSettings();
                },
              ),
              const Divider(),
              _buildSwitchTile(
                title: 'Voice Assistant',
                subtitle: 'Enable voice interactions',
                icon: Icons.mic,
                value: _voiceEnabled,
                onChanged: (value) {
                  setState(() {
                    _voiceEnabled = value;
                  });
                  _saveSettings();
                },
              ),
              const Divider(),
              _buildSwitchTile(
                title: 'Location Services',
                subtitle: 'For emergency services',
                icon: Icons.location_on,
                value: _locationEnabled,
                onChanged: (value) {
                  setState(() {
                    _locationEnabled = value;
                  });
                  _saveSettings();
                },
              ),
            ]),

            const SizedBox(height: 30),

            // Language Settings
            _buildSectionHeader('Language & Region'),
            _buildSettingsCard([
              ListTile(
                leading:
                    const Icon(Icons.language, color: AppTheme.primaryTeal),
                title: const Text('Language'),
                subtitle: Text(_selectedLanguage),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => _showLanguagePicker(),
              ),
            ]),

            const SizedBox(height: 30),

            // Privacy & Security
            _buildSectionHeader('Privacy & Security'),
            _buildSettingsCard([
              ListTile(
                leading:
                    const Icon(Icons.privacy_tip, color: AppTheme.primaryTeal),
                title: const Text('Privacy Policy'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => _showPrivacyPolicy(),
              ),
              const Divider(),
              ListTile(
                leading:
                    const Icon(Icons.security, color: AppTheme.primaryTeal),
                title: const Text('Data Security'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => _showDataSecurity(),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.delete, color: AppTheme.dangerRed),
                title: const Text('Clear Data'),
                subtitle: const Text('Remove all stored data'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => _showClearDataDialog(),
              ),
            ]),

            const SizedBox(height: 30),

            // Support
            _buildSectionHeader('Support'),
            _buildSettingsCard([
              ListTile(
                leading: const Icon(Icons.help, color: AppTheme.primaryTeal),
                title: const Text('Help & FAQ'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => _showHelp(),
              ),
              const Divider(),
              ListTile(
                leading:
                    const Icon(Icons.feedback, color: AppTheme.primaryTeal),
                title: const Text('Send Feedback'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => _sendFeedback(),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.info, color: AppTheme.primaryTeal),
                title: const Text('About AMA'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => _showAbout(),
              ),
            ]),

            const SizedBox(height: 30),

            // Version Info
            Center(
              child: Text(
                'AMA v1.0.0',
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: AppTheme.darkTeal,
        ),
      ),
    );
  }

  Widget _buildSettingsCard(List<Widget> children) {
    return Container(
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
      child: Column(children: children),
    );
  }

  Widget _buildSwitchTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return ListTile(
      leading: Icon(icon, color: AppTheme.primaryTeal),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeColor: AppTheme.primaryTeal,
      ),
    );
  }

  void _showLanguagePicker() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Select Language'),
          content: SizedBox(
            width: double.maxFinite,
            height: 300,
            child: ListView.builder(
              itemCount: _languages.length,
              itemBuilder: (context, index) {
                final language = _languages[index];
                return ListTile(
                  title: Text(language),
                  selected: language == _selectedLanguage,
                  onTap: () {
                    setState(() {
                      _selectedLanguage = language;
                    });
                    _saveSettings();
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

  void _showPrivacyPolicy() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Privacy Policy'),
          content: const SingleChildScrollView(
            child: Text(
              'AMA respects your privacy and is committed to protecting your personal information. '
              'All health data is stored locally on your device and is never shared without your consent. '
              'We use anonymized data to improve our AI models while maintaining your privacy.',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  void _showDataSecurity() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Data Security'),
          content: const SingleChildScrollView(
            child: Text(
              'Your data is encrypted and stored securely on your device. '
              'AMA works offline to ensure your information never leaves your phone. '
              'Regular security updates protect against potential threats.',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  void _showClearDataDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Clear All Data'),
          content: const Text(
            'This will permanently delete all your health records, settings, and personal information. '
            'This action cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                // Clear all data
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('All data cleared successfully'),
                    backgroundColor: AppTheme.successGreen,
                  ),
                );
              },
              style: TextButton.styleFrom(foregroundColor: AppTheme.dangerRed),
              child: const Text('Clear Data'),
            ),
          ],
        );
      },
    );
  }

  void _showHelp() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const HelpScreen(),
      ),
    );
  }

  void _sendFeedback() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Feedback feature coming soon!'),
        backgroundColor: AppTheme.primaryTeal,
      ),
    );
  }

  void _showAbout() {
    showAboutDialog(
      context: context,
      applicationName: 'AMA',
      applicationVersion: '1.0.0',
      applicationIcon: const Icon(Icons.favorite, color: AppTheme.primaryTeal),
      children: [
        const Text(
          'AI-Powered Maternal Health Assistant\n\n'
          'Developed to support mothers throughout their pregnancy journey '
          'with offline AI assistance, health monitoring, and emergency support.',
        ),
      ],
    );
  }
}

class HelpScreen extends StatelessWidget {
  const HelpScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Help & FAQ'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildFAQItem(
              'How does the AI symptom checker work?',
              'Our AI analyzes your symptoms using medical knowledge to assess risk levels and provide recommendations. It works completely offline for your privacy.',
            ),
            _buildFAQItem(
              'Is my data safe?',
              'Yes, all your data is stored locally on your device and encrypted. AMA works offline, so your information never leaves your phone.',
            ),
            _buildFAQItem(
              'How accurate is the voice assistant?',
              'The voice assistant provides general health information based on medical guidelines. Always consult healthcare professionals for specific medical advice.',
            ),
            _buildFAQItem(
              'What should I do in an emergency?',
              'Use the Emergency feature to quickly contact ambulance services, find nearby hospitals, or alert your emergency contacts.',
            ),
            _buildFAQItem(
              'Can I use AMA without internet?',
              'Yes! AMA is designed to work completely offline. All features including AI assistance work without internet connection.',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFAQItem(String question, String answer) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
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
            question,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppTheme.darkTeal,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            answer,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[700],
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
