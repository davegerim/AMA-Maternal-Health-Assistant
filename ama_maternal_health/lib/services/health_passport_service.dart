import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import '../models/user_profile.dart';

class HealthPassportService {
  // Generate QR code data from user profile
  static String generateQRData(UserProfile profile) {
    // Create a simplified version of the profile for QR code
    Map<String, dynamic> qrData = {
      'id': profile.id,
      'name': profile.name,
      'age': profile.age,
      'bloodType': 'O+', // Default, can be added to UserProfile later
      'emergencyContact': profile.emergencyContact,
      'dueDate': profile.dueDate.toIso8601String(),
      'currentWeek': profile.currentWeek,
      'riskLevel': profile.riskLevel,
      'bpStatus': profile.bpStatus,
      'timestamp': DateTime.now().toIso8601String(),
    };

    return jsonEncode(qrData);
  }

  // Generate QR code widget
  static Widget generateQRCode(String data, {double size = 200}) {
    return QrImageView(
      data: data,
      version: QrVersions.auto,
      size: size,
      backgroundColor: Colors.white,
      errorCorrectionLevel: QrErrorCorrectLevel.M,
    );
  }

  // Format health passport data for display
  static Map<String, dynamic> formatPassportData(UserProfile profile) {
    return {
      'personalInfo': {
        'name': profile.name,
        'age': '${profile.age} years',
        'bloodType': 'O+', // Default
        'emergencyContact': profile.emergencyContact,
        'location': profile.location,
      },
      'pregnancyInfo': {
        'dueDate': _formatDate(profile.dueDate),
        'currentWeek': '${profile.currentWeek} weeks',
        'trimester': _getTrimester(profile.currentWeek),
        'lastANCVisit': _formatDate(
            DateTime.now().subtract(const Duration(days: 7))), // Mock data
      },
      'medicalHistory': {
        'previousPregnancies': '1', // Mock data
        'allergies': 'None known',
        'chronicConditions': profile.healthIssues.isEmpty
            ? 'None'
            : profile.healthIssues.join(', '),
        'currentMedications': 'Prenatal vitamins',
      },
      'recentAssessments': [
        {
          'name': 'Symptom Check',
          'status': 'Low Risk',
          'date': 'Today',
          'color': 'success',
        },
        {
          'name': 'Blood Pressure',
          'status': profile.bpStatus,
          'date': _formatDate(DateTime.now().subtract(const Duration(days: 7))),
          'color': profile.hasNormalBP ? 'success' : 'warning',
        },
        {
          'name': 'Weight Gain',
          'status': 'On Track',
          'date': _formatDate(DateTime.now().subtract(const Duration(days: 7))),
          'color': 'success',
        },
      ],
    };
  }

  // Share health passport as text
  static Future<void> sharePassport(UserProfile profile) async {
    try {
      String passportText = _generatePassportText(profile);

      await Share.share(
        passportText,
        subject: 'Health Passport - ${profile.name}',
      );
    } catch (e) {
      print('Failed to share passport: $e');
      rethrow;
    }
  }

  // Generate passport text for sharing
  static String _generatePassportText(UserProfile profile) {
    StringBuffer text = StringBuffer();

    text.writeln('🏥 DIGITAL HEALTH PASSPORT');
    text.writeln('========================');
    text.writeln();

    text.writeln('👤 PERSONAL INFORMATION');
    text.writeln('Name: ${profile.name}');
    text.writeln('Age: ${profile.age} years');
    text.writeln('Blood Type: O+');
    text.writeln('Emergency Contact: ${profile.emergencyContact}');
    text.writeln('Location: ${profile.location}');
    text.writeln();

    text.writeln('🤱 CURRENT PREGNANCY');
    text.writeln('Due Date: ${_formatDate(profile.dueDate)}');
    text.writeln('Current Week: ${profile.currentWeek} weeks');
    text.writeln('Trimester: ${_getTrimester(profile.currentWeek)}');
    text.writeln();

    text.writeln('🏥 MEDICAL HISTORY');
    text.writeln('Previous Pregnancies: 1');
    text.writeln('Allergies: None known');
    text.writeln(
        'Chronic Conditions: ${profile.healthIssues.isEmpty ? 'None' : profile.healthIssues.join(', ')}');
    text.writeln('Current Medications: Prenatal vitamins');
    text.writeln();

    text.writeln('📊 RECENT ASSESSMENTS');
    text.writeln(
        'Blood Pressure: ${profile.bpStatus} (${profile.systolicBP}/${profile.diastolicBP})');
    text.writeln('Risk Level: ${profile.riskLevel}');
    text.writeln();

    text.writeln('Generated on: ${_formatDate(DateTime.now())}');
    text.writeln('QR Code Data: ${generateQRData(profile)}');

    return text.toString();
  }

  // Save passport as text file (web-compatible)
  static Future<String?> savePassportAsFile(UserProfile profile) async {
    try {
      // Check if we're on web platform
      if (kIsWeb) {
        // For web, we'll just return null and use text sharing instead
        return null;
      }

      final directory = await getTemporaryDirectory();
      final file = File('${directory.path}/health_passport_${profile.id}.txt');

      String passportText = _generatePassportText(profile);
      await file.writeAsString(passportText);

      return file.path;
    } catch (e) {
      print('Failed to save passport file: $e');
      return null;
    }
  }

  // Share passport as file (web-compatible)
  static Future<void> sharePassportAsFile(UserProfile profile) async {
    try {
      String? filePath = await savePassportAsFile(profile);

      if (filePath != null) {
        // Native platforms - share as file
        await Share.shareXFiles(
          [XFile(filePath)],
          subject: 'Health Passport - ${profile.name}',
          text: 'Health Passport for ${profile.name}',
        );
      } else {
        // Web platform - share as text
        await sharePassport(profile);
      }
    } catch (e) {
      print('Failed to share passport file: $e');
      // Fallback to text sharing
      await sharePassport(profile);
    }
  }

  // Helper methods
  static String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  static String _getTrimester(int week) {
    if (week <= 12) return 'First';
    if (week <= 26) return 'Second';
    return 'Third';
  }

  // Get color for assessment status
  static String getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'low risk':
      case 'normal':
      case 'on track':
        return 'success';
      case 'medium risk':
      case 'warning':
        return 'warning';
      case 'high risk':
      case 'high':
        return 'danger';
      default:
        return 'info';
    }
  }
}
