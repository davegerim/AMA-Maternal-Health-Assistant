class UserProfile {
  final String id;
  final String name;
  final String userType; // 'pregnant_woman' or 'chw'
  final int age;
  final double weight;
  final int systolicBP;
  final int diastolicBP;
  final List<String> healthIssues;
  final String emergencyContact;
  final String location;
  final DateTime? lastPeriodDate;
  final DateTime? conceptionDate;
  final DateTime dueDate;
  final int currentWeek;
  final DateTime createdAt;

  UserProfile({
    required this.id,
    required this.name,
    required this.userType,
    required this.age,
    required this.weight,
    required this.systolicBP,
    required this.diastolicBP,
    required this.healthIssues,
    required this.emergencyContact,
    required this.location,
    this.lastPeriodDate,
    this.conceptionDate,
    required this.dueDate,
    required this.currentWeek,
    required this.createdAt,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'],
      name: json['name'],
      userType: json['userType'],
      age: json['age'],
      weight: json['weight'].toDouble(),
      systolicBP: json['systolicBP'],
      diastolicBP: json['diastolicBP'],
      healthIssues: List<String>.from(json['healthIssues']),
      emergencyContact: json['emergencyContact'],
      location: json['location'],
      lastPeriodDate: json['lastPeriodDate'] != null
          ? DateTime.parse(json['lastPeriodDate'])
          : null,
      conceptionDate: json['conceptionDate'] != null
          ? DateTime.parse(json['conceptionDate'])
          : null,
      dueDate: DateTime.parse(json['dueDate']),
      currentWeek: json['currentWeek'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'userType': userType,
      'age': age,
      'weight': weight,
      'systolicBP': systolicBP,
      'diastolicBP': diastolicBP,
      'healthIssues': healthIssues,
      'emergencyContact': emergencyContact,
      'location': location,
      'lastPeriodDate': lastPeriodDate?.toIso8601String(),
      'conceptionDate': conceptionDate?.toIso8601String(),
      'dueDate': dueDate.toIso8601String(),
      'currentWeek': currentWeek,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  // Helper methods
  bool get hasHighBP => systolicBP > 140 || diastolicBP > 90;
  bool get hasLowBP => systolicBP < 90 || diastolicBP < 60;
  bool get hasNormalBP => !hasHighBP && !hasLowBP;

  String get bpStatus {
    if (hasHighBP) return 'High';
    if (hasLowBP) return 'Low';
    return 'Normal';
  }

  bool get hasHighRiskConditions {
    return healthIssues.any((issue) => [
          'Diabetes',
          'High Blood Pressure',
          'Heart Disease',
          'Previous Pregnancy Complications'
        ].contains(issue));
  }

  String get riskLevel {
    if (hasHighRiskConditions || hasHighBP) return 'High';
    if (healthIssues.isNotEmpty) return 'Medium';
    return 'Low';
  }
}
