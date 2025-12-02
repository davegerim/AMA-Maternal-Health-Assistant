import 'package:flutter/foundation.dart';

class PregnancyProvider with ChangeNotifier {
  DateTime? _dueDate;
  String _motherName = '';
  int _currentWeek = 0;
  int _daysUntilDue = 0;

  DateTime? get dueDate => _dueDate;
  String get motherName => _motherName;
  int get currentWeek => _currentWeek;
  int get daysUntilDue => _daysUntilDue;

  void setDueDate(DateTime dueDate) {
    _dueDate = dueDate;
    _calculatePregnancyProgress();
    notifyListeners();
  }

  void setMotherName(String name) {
    _motherName = name;
    notifyListeners();
  }

  void _calculatePregnancyProgress() {
    if (_dueDate == null) return;

    final now = DateTime.now();
    final pregnancyStart = _dueDate!.subtract(const Duration(days: 280));
    final daysSinceStart = now.difference(pregnancyStart).inDays;

    _currentWeek = (daysSinceStart / 7).floor().clamp(0, 40);
    _daysUntilDue = _dueDate!.difference(now).inDays.clamp(0, 280);
  }

  // Additional methods for compatibility
  void updateWeek(int week) {
    if (week >= 1 && week <= 40) {
      _currentWeek = week;
      notifyListeners();
    }
  }

  double get progressPercentage => _currentWeek / 40.0;

  String get currentTrimester {
    if (_currentWeek <= 12) {
      return 'First Trimester';
    } else if (_currentWeek <= 27) {
      return 'Second Trimester';
    } else {
      return 'Third Trimester';
    }
  }

  String get currentTrimesterEn {
    if (_currentWeek <= 12) {
      return 'First';
    } else if (_currentWeek <= 27) {
      return 'Second';
    } else {
      return 'Third';
    }
  }

  String get currentPhaseDescription {
    if (_currentWeek <= 12) {
      return 'Your baby\'s organs are forming';
    } else if (_currentWeek <= 27) {
      return 'Your baby is growing rapidly';
    } else {
      return 'Preparing for birth';
    }
  }

  String get currentPhaseDescriptionEn {
    if (_currentWeek <= 12) {
      return 'Baby\'s organs are forming';
    } else if (_currentWeek <= 27) {
      return 'Baby is growing rapidly';
    } else {
      return 'Preparing for birth';
    }
  }

  // Persistence methods
  Future<void> _saveToPersistence() async {
    // Implementation for saving to SharedPreferences
  }

  Future<void> loadFromPersistence() async {
    // Implementation for loading from SharedPreferences
    notifyListeners();
  }
}
