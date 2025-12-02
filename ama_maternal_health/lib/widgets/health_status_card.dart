import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/theme.dart';
import '../services/api_service.dart';

class HealthStatusCard extends StatefulWidget {
  const HealthStatusCard({Key? key}) : super(key: key);

  @override
  State<HealthStatusCard> createState() => _HealthStatusCardState();
}

class _HealthStatusCardState extends State<HealthStatusCard> {
  int _systolicBP = 0;
  int _diastolicBP = 0;
  List<String> _healthIssues = [];
  double _weight = 0;

  @override
  void initState() {
    super.initState();
    _loadHealthData();
  }

  Future<void> _loadHealthData() async {
    final prefs = await SharedPreferences.getInstance();

    // Load from local storage first
    setState(() {
      _systolicBP = prefs.getInt('systolic_bp') ?? 0;
      _diastolicBP = prefs.getInt('diastolic_bp') ?? 0;
      _healthIssues = prefs.getStringList('health_issues') ?? [];
      _weight = prefs.getDouble('user_weight') ?? 0;
    });

    // If local data is empty, try to fetch from backend
    if (_systolicBP == 0 && _diastolicBP == 0 && _weight == 0) {
      try {
        final apiService = ApiService();
        final hasMaternalProfile = await apiService.hasMaternalProfile();

        if (hasMaternalProfile) {
          final maternalProfile = await apiService.getMaternalProfile();
          if (maternalProfile != null) {
            setState(() {
              _systolicBP = maternalProfile['systolicBP'] ?? 0;
              _diastolicBP = maternalProfile['diastolicBP'] ?? 0;
              _weight = maternalProfile['weight']?.toDouble() ?? 0.0;

              // Parse health issues string to list
              if (maternalProfile['healthIssues'] != null) {
                final healthIssuesString = maternalProfile['healthIssues'];
                _healthIssues = healthIssuesString
                    .split(',')
                    .map((e) => e.trim())
                    .where((e) => e.isNotEmpty)
                    .toList();
              }
            });

            // Save to local storage for future use
            await prefs.setInt('systolic_bp', _systolicBP);
            await prefs.setInt('diastolic_bp', _diastolicBP);
            await prefs.setDouble('user_weight', _weight);
            await prefs.setStringList('health_issues', _healthIssues);
          }
        }
      } catch (e) {
        print('Failed to load health data from backend: $e');
        // Keep using local data if backend fails
      }
    }
  }

  String _getBPStatus() {
    if (_systolicBP == 0 || _diastolicBP == 0) return 'Not recorded';
    if (_systolicBP < 120 && _diastolicBP < 80) return 'Normal';
    if (_systolicBP < 130 && _diastolicBP < 80) return 'Elevated';
    if (_systolicBP < 140 || _diastolicBP < 90) return 'High Stage 1';
    return 'High Stage 2';
  }

  Color _getBPColor() {
    final status = _getBPStatus();
    switch (status) {
      case 'Normal':
        return AppTheme.successGreen;
      case 'Elevated':
        return AppTheme.warningOrange;
      case 'High Stage 1':
      case 'High Stage 2':
        return AppTheme.dangerRed;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Health Status Overview',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppTheme.darkViolet,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Current health metrics and status',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),

          const SizedBox(height: 20),

          // Blood Pressure
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: _getBPColor().withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.favorite,
                  color: _getBPColor(),
                  size: 20,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Blood Pressure',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.darkViolet,
                      ),
                    ),
                    Text(
                      _systolicBP > 0
                          ? '$_systolicBP/$_diastolicBP mmHg'
                          : 'Not recorded',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _getBPColor().withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _getBPStatus(),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _getBPColor(),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Weight
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppTheme.infoBlue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.monitor_weight,
                  color: AppTheme.infoBlue,
                  size: 20,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Weight',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.darkViolet,
                      ),
                    ),
                    Text(
                      _weight > 0
                          ? '${_weight.toStringAsFixed(1)} kg'
                          : 'Not recorded',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Health Issues
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: _healthIssues.isEmpty
                      ? AppTheme.successGreen.withOpacity(0.1)
                      : AppTheme.warningOrange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  _healthIssues.isEmpty ? Icons.check_circle : Icons.warning,
                  color: _healthIssues.isEmpty
                      ? AppTheme.successGreen
                      : AppTheme.warningOrange,
                  size: 20,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Health Conditions',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.darkViolet,
                      ),
                    ),
                    Text(
                      _healthIssues.isEmpty
                          ? 'No conditions reported'
                          : '${_healthIssues.length} condition(s)',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              if (_healthIssues.isNotEmpty)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppTheme.warningOrange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Monitor',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.warningOrange,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
