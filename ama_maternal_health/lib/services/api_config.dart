import 'dart:io';
import 'package:flutter/foundation.dart';

class ApiConfig {
  // ===== NESTJS BACKEND CONFIGURATION =====
  // AMA Maternal Health Backend API Configuration

  // Dynamic base URL based on platform
  static String get nestBaseUrl {
    print('=== API CONFIG DEBUG ===');
    print('kIsWeb: $kIsWeb');
    print('Platform.isAndroid: ${!kIsWeb && Platform.isAndroid}');
    print('Platform.isIOS: ${!kIsWeb && Platform.isIOS}');

    // Force localhost for web environments
    if (kIsWeb) {
      print('Using WEB URL: http://localhost:3000/api');
      return 'http://localhost:3000/api';
    }

    // For mobile platforms - use your computer's actual IP address
    try {
      if (Platform.isAndroid) {
        // Use your computer's actual IP address here
        // Your computer's IP: 192.168.1.36
        print('Using ANDROID URL: http://192.168.1.36:3000/api');
        return 'http://192.168.1.36:3000/api';
      } else if (Platform.isIOS) {
        print('Using IOS URL: http://localhost:3000/api');
        return 'http://localhost:3000/api';
      }
    } catch (e) {
      print('Platform detection failed, using localhost: $e');
    }

    print('Using DEFAULT URL: http://localhost:3000/api');
    return 'http://localhost:3000/api';
  }

  // Manual override for web mode (use this if platform detection fails)
  static String get webBaseUrl => 'http://localhost:3000/api';

  // NestJS API Endpoints
  static const String authEndpoint = '/auth';
  static const String maternalHealthEndpoint = '/maternal-health';

  // ===== EXTERNAL API CONFIGURATION =====
  // Addis Assistant API Configuration (for voice services)
  static const String baseUrl = 'https://api.addisassistant.com/api/v1';

  // Addis Assistant API key
  // Get your API key from: https://addisassistant.com/api
  static const String apiKey =
      'sk_830ab5fb-6c79-4276-83d8-7a653ad97670_dc8b5a35c6b01dcd16db4bb725913c8f507eec98f4af6aeaf8f19ad1e8e83295';

  // Google Cloud API key for Speech services
  // Get your API key from: https://console.cloud.google.com/
  static const String googleApiKey = 'YOUR_GOOGLE_CLOUD_API_KEY_HERE';

  // External API Endpoints
  static const String chatGenerateEndpoint = '/chat_generate';
  static const String speechToTextEndpoint = '/speech_to_text';
  static const String textToSpeechEndpoint = '/text_to_speech';

  // Alternative TTS endpoints to try based on common API patterns
  static const String ttsEndpoint1 = '/tts';
  static const String ttsEndpoint2 = '/synthesize';
  static const String ttsEndpoint3 = '/speech';

  // Request timeouts
  static const int connectTimeoutSeconds = 15;
  static const int receiveTimeoutSeconds = 15;

  // Language settings
  static const String defaultLanguage = 'am'; // Amharic
  static const String defaultVoice = 'female';

  // ===== NESTJS BACKEND METHODS =====
  // Get base URL for NestJS backend
  static String getNestBaseUrl() {
    return nestBaseUrl;
  }

  // ===== EXTERNAL API METHODS =====
  // Check if API key is configured
  static bool get isApiKeyConfigured =>
      apiKey.isNotEmpty && apiKey != 'YOUR_VALID_API_KEY_HERE';

  // Get API key with validation
  static String getApiKey() {
    if (!isApiKeyConfigured) {
      throw Exception(
          'API key not configured. Please update api_config.dart with your valid API key.');
    }
    return apiKey;
  }

  // Get Google API key with validation
  static String getGoogleApiKey() {
    if (googleApiKey.isEmpty ||
        googleApiKey == 'YOUR_GOOGLE_CLOUD_API_KEY_HERE') {
      throw Exception(
          'Google Cloud API key not configured. Please update api_config.dart with your valid Google Cloud API key.');
    }
    return googleApiKey;
  }

  // Check if Google API key is configured
  static bool get isGoogleApiKeyConfigured =>
      googleApiKey.isNotEmpty &&
      googleApiKey != 'YOUR_GOOGLE_CLOUD_API_KEY_HERE';
}
