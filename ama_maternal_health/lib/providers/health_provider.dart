import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HealthProvider with ChangeNotifier {
  List<String> _symptoms = [];
  String _riskLevel = 'Low';
  List<String> _recommendations = [];
  List<HealthAssessment> _assessmentHistory = [];
  List<String> _medications = [];
  Map<String, dynamic> _vitals = {};

  // Ethiopian cultural health considerations
  Map<String, String> _symptomTranslations = {
    'Severe headache': 'ከባድ ራስ ምታት',
    'Blurred vision': 'የማየት ችግር',
    'Severe abdominal pain': 'ከባድ የሆድ ህመም',
    'Heavy bleeding': 'ከባድ ደም መፍሰስ',
    'Swelling': 'እብጠት',
    'Nausea': 'ማቅለሽለሽ',
    'Fatigue': 'ድካም',
    'Mild headache': 'ቀላል ራስ ምታት',
    'Back pain': 'የጀርባ ህመም',
    'Dizziness': 'ማዞር',
    'Shortness of breath': 'የመተንፈስ ችግር',
    'Fever': 'ትኩሳት',
  };

  // Getters
  List<String> get symptoms => _symptoms;
  String get riskLevel => _riskLevel;
  List<String> get recommendations => _recommendations;
  List<HealthAssessment> get assessmentHistory => _assessmentHistory;
  List<String> get medications => _medications;
  Map<String, dynamic> get vitals => _vitals;

  // Ethiopian danger signs (in Amharic and English)
  List<Map<String, String>> get dangerSigns {
    return [
      {
        'amharic': 'ከባድ ራስ ምታት ከማየት ችግር ጋር',
        'english': 'Severe headache with blurred vision',
        'severity': 'high'
      },
      {
        'amharic': 'ከባድ ደም መፃፍ',
        'english': 'Heavy bleeding',
        'severity': 'high'
      },
      {
        'amharic': 'ከባድ የሆድ ህመም',
        'english': 'Severe abdominal pain',
        'severity': 'high'
      },
      {
        'amharic': 'ከ38°C በላይ ትኩሳት',
        'english': 'Fever over 38°C',
        'severity': 'high'
      },
      {
        'amharic': 'የመተንፈስ ችግር',
        'english': 'Difficulty breathing',
        'severity': 'high'
      },
      {
        'amharic': 'ድንገተኛ የፊት እና የእጅ እብጠት',
        'english': 'Sudden swelling of face and hands',
        'severity': 'high'
      },
      {
        'amharic': 'ከሴት ብልት ውሃ መፍሰስ',
        'english': 'Leaking fluid from vagina',
        'severity': 'medium'
      },
    ];
  }

  // Traditional Ethiopian remedies (for informational purposes only)
  Map<String, Map<String, String>> get traditionalRemedies {
    return {
      'Nausea': {
        'amharic': 'ዝንጅብል ወይም የሎሚ ውሃ',
        'english': 'Ginger or lemon water',
        'note': 'Traditional remedy - consult healthcare provider'
      },
      'Fatigue': {
        'amharic': 'በቂ እረፍት እና ጤናማ ምግብ',
        'english': 'Adequate rest and healthy food',
        'note': 'Traditional wisdom'
      },
      'Back pain': {
        'amharic': 'ቀላል የአካል ብቃት እንቅስቃሴ',
        'english': 'Gentle exercise and stretching',
        'note': 'Traditional practice'
      },
    };
  }

  // Methods
  void addSymptom(String symptom) {
    if (!_symptoms.contains(symptom)) {
      _symptoms.add(symptom);
      _assessRisk();
      _generateRecommendations();
      notifyListeners();
    }
  }

  void removeSymptom(String symptom) {
    _symptoms.remove(symptom);
    _assessRisk();
    _generateRecommendations();
    notifyListeners();
  }

  void clearSymptoms() {
    _symptoms.clear();
    _riskLevel = 'Low';
    _recommendations.clear();
    notifyListeners();
  }

  void addMedication(String medication) {
    _medications.add(medication);
    notifyListeners();
  }

  void updateVitals(Map<String, dynamic> newVitals) {
    _vitals.addAll(newVitals);
    notifyListeners();
  }

  // AI-powered risk assessment (simplified)
  void _assessRisk() {
    if (_symptoms.isEmpty) {
      _riskLevel = 'Low';
      return;
    }

    // High-risk symptoms
    final highRiskSymptoms = [
      'Severe headache',
      'Blurred vision',
      'Severe abdominal pain',
      'Heavy bleeding',
      'Shortness of breath',
      'Fever',
    ];

    // Medium-risk symptoms
    final mediumRiskSymptoms = [
      'Swelling',
      'Dizziness',
    ];

    bool hasHighRisk =
        _symptoms.any((symptom) => highRiskSymptoms.contains(symptom));
    bool hasMediumRisk =
        _symptoms.any((symptom) => mediumRiskSymptoms.contains(symptom));

    // Combination risk assessment
    if (hasHighRisk || _symptoms.length >= 3) {
      _riskLevel = 'High';
    } else if (hasMediumRisk || _symptoms.length >= 2) {
      _riskLevel = 'Medium';
    } else {
      _riskLevel = 'Low';
    }
  }

  void _generateRecommendations() {
    _recommendations.clear();

    if (_symptoms.isEmpty) {
      _recommendations.add('ጤናማ ነዎት! መደበኛ ክትትል ይቀጥሉ።');
      _recommendations.add('You appear healthy! Continue regular monitoring.');
      return;
    }

    switch (_riskLevel) {
      case 'High':
        _recommendations.addAll([
          'ወዲያውኑ የጤና ባለሙያ ያማክሩ!',
          'Consult a healthcare professional immediately!',
          'የአደጋ ጊዜ ቁጥር ይደውሉ ወይም ወደ ሆስፒታል ይሂዱ',
          'Call emergency number or go to hospital',
          'ከቤተሰብ አባል ወይም ጓደኛ ጋር ይሁኑ',
          'Stay with a family member or friend',
        ]);
        break;
      case 'Medium':
        _recommendations.addAll([
          'በ24 ሰዓት ውስጥ የጤና ባለሙያ ያማክሩ',
          'Consult healthcare professional within 24 hours',
          'ምልክቶችዎን በጥንቃቄ ይከታተሉ',
          'Monitor your symptoms carefully',
          'በቂ እረፍት ያድርጉ እና ውሃ ይጠጡ',
          'Get adequate rest and stay hydrated',
        ]);
        break;
      case 'Low':
        _recommendations.addAll([
          'ምልክቶችዎን ይከታተሉ',
          'Monitor your symptoms',
          'በቂ እረፍት ያድርጉ',
          'Get adequate rest',
          'ጤናማ ምግብ ይመገቡ',
          'Eat healthy foods',
          'ምልክቶች ከባድ ከሆኑ የጤና ባለሙያ ያማክሩ',
          'Consult healthcare provider if symptoms worsen',
        ]);
        break;
    }

    // Add traditional Ethiopian wisdom
    if (_symptoms.contains('Nausea')) {
      _recommendations.add('ባህላዊ ምክር: ዝንጅብል ወይም የሎሚ ውሃ ይሞክሩ');
      _recommendations.add('Traditional advice: Try ginger or lemon water');
    }

    if (_symptoms.contains('Back pain')) {
      _recommendations.add('ባህላዊ ምክር: ቀላል የአካል ብቃት እንቅስቃሴ ያድርጉ');
      _recommendations.add('Traditional advice: Do gentle exercises');
    }
  }

  // Save assessment to history
  void saveAssessment() {
    final assessment = HealthAssessment(
      date: DateTime.now(),
      symptoms: List.from(_symptoms),
      riskLevel: _riskLevel,
      recommendations: List.from(_recommendations),
    );

    _assessmentHistory.insert(0, assessment);

    // Keep only last 50 assessments
    if (_assessmentHistory.length > 50) {
      _assessmentHistory = _assessmentHistory.take(50).toList();
    }

    _saveToPersistence();
    notifyListeners();
  }

  // Get risk level color
  Color getRiskColor() {
    switch (_riskLevel) {
      case 'High':
        return Colors.red;
      case 'Medium':
        return Colors.orange;
      case 'Low':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  // Get Ethiopian translation of symptom
  String getSymptomTranslation(String symptom) {
    return _symptomTranslations[symptom] ?? symptom;
  }

  // Check if symptom is a danger sign
  bool isDangerSign(String symptom) {
    final dangerSymptoms = dangerSigns.map((sign) => sign['english']).toList();
    return dangerSymptoms.contains(symptom);
  }

  // Get emergency contacts (Ethiopian context)
  List<Map<String, String>> get emergencyContacts {
    return [
      {
        'name': 'አደጋ ጊዜ',
        'nameEn': 'Emergency',
        'number': '911',
        'type': 'emergency'
      },
      {
        'name': 'የጤና ማዕከል',
        'nameEn': 'Health Center',
        'number': '8080',
        'type': 'health'
      },
      {
        'name': 'የእናቶች ጤንነት መስመር',
        'nameEn': 'Maternal Health Hotline',
        'number': '952',
        'type': 'maternal'
      },
    ];
  }

  // Weekly health tips based on Ethiopian context
  List<Map<String, String>> getWeeklyHealthTips(int week) {
    final tips = <Map<String, String>>[];

    if (week <= 12) {
      tips.addAll([
        {
          'amharic': 'ፎሊክ አሲድ ይውሰዱ',
          'english': 'Take folic acid supplements',
          'category': 'nutrition'
        },
        {
          'amharic': 'ቡና እና ሻይ ይቀንሱ',
          'english': 'Reduce coffee and tea intake',
          'category': 'lifestyle'
        },
      ]);
    } else if (week <= 27) {
      tips.addAll([
        {
          'amharic': 'ካልሲየም የበዛ ምግብ ይመገቡ',
          'english': 'Eat calcium-rich foods',
          'category': 'nutrition'
        },
        {
          'amharic': 'መደበኛ የአካል ብቃት እንቅስቃሴ ያድርጉ',
          'english': 'Do regular gentle exercise',
          'category': 'exercise'
        },
      ]);
    } else {
      tips.addAll([
        {
          'amharic': 'ለወሊድ ዝግጅት ያድርጉ',
          'english': 'Prepare for delivery',
          'category': 'preparation'
        },
        {
          'amharic': 'የልጅ እንቅስቃሴ ይከታተሉ',
          'english': 'Monitor baby movements',
          'category': 'monitoring'
        },
      ]);
    }

    return tips;
  }

  // Persistence methods
  Future<void> _saveToPersistence() async {
    final prefs = await SharedPreferences.getInstance();

    // Save assessment history
    final historyJson = _assessmentHistory
        .map((assessment) => {
              'date': assessment.date.toIso8601String(),
              'symptoms': assessment.symptoms,
              'riskLevel': assessment.riskLevel,
              'recommendations': assessment.recommendations,
            })
        .toList();

    await prefs.setString('assessment_history', historyJson.toString());
  }

  Future<void> loadFromPersistence() async {
    final prefs = await SharedPreferences.getInstance();

    // Load assessment history (simplified - in real app, use proper JSON parsing)
    final historyString = prefs.getString('assessment_history');
    if (historyString != null) {
      // In a real app, properly parse JSON here
      // For now, we'll start with empty history
      _assessmentHistory = [];
    }

    notifyListeners();
  }
}

// Health Assessment model
class HealthAssessment {
  final DateTime date;
  final List<String> symptoms;
  final String riskLevel;
  final List<String> recommendations;

  HealthAssessment({
    required this.date,
    required this.symptoms,
    required this.riskLevel,
    required this.recommendations,
  });

  String get formattedDate {
    return '${date.day}/${date.month}/${date.year}';
  }

  String get ethiopianFormattedDate {
    // Simplified Ethiopian date format
    final ethiopianYear = date.year - 7;
    return '${date.day}/${date.month}/$ethiopianYear ዓ.ም';
  }
}
