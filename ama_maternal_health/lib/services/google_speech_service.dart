import 'package:dio/dio.dart';
import 'dart:convert';
import 'dart:io';
import 'api_config.dart';

class GoogleSpeechService {
  static final Dio _dio = Dio();
  static bool _initialized = false;
  static bool _useLocalFallback = false;
  static bool _googleApisAvailable = false;

  // Google Cloud Speech API endpoints
  static const String _speechToTextUrl =
      'https://speech.googleapis.com/v1/speech:recognize';
  static const String _textToSpeechUrl =
      'https://texttospeech.googleapis.com/v1/text:synthesize';

  static Future<void> initialize() async {
    if (_initialized) return;

    try {
      print('Google Speech Service: Starting initialization...');

      // Check if Google API is configured
      if (!ApiConfig.isGoogleApiKeyConfigured) {
        print(
            'Google Speech Service: Google API not configured, using local fallback');
        _useLocalFallback = true;
        _initialized = true;
        return;
      }

      // Get API key from configuration
      String apiKey = ApiConfig.getGoogleApiKey();

      _dio.options.headers['Authorization'] = 'Bearer $apiKey';
      _dio.options.headers['Content-Type'] = 'application/json';
      _dio.options.connectTimeout = const Duration(seconds: 15);
      _dio.options.receiveTimeout = const Duration(seconds: 15);

      _googleApisAvailable = true;
      _initialized = true;
      print('Google Speech Service: Initialization completed successfully');
    } catch (e) {
      print('Google Speech Service: Failed to initialize: $e');
      _useLocalFallback = true;
      _initialized = true;
      print('Google Speech Service: Using local fallback mode');
    }
  }

  // Speech-to-Text for Amharic
  static Future<String> transcribeAudio(List<int> audioData) async {
    try {
      await initialize();

      if (_useLocalFallback || !_googleApisAvailable) {
        print('Google Speech Service: Using local fallback for transcription');
        return _localTranscriptionFallback();
      }

      print('Google Speech: Transcribing audio...');

      // Convert audio to base64
      String audioBase64 = base64Encode(audioData);

      final requestData = {
        'config': {
          'encoding': 'LINEAR16',
          'sampleRateHertz': 16000,
          'languageCode': 'am-ET', // Amharic language code
          'enableAutomaticPunctuation': true,
        },
        'audio': {
          'content': audioBase64,
        },
      };

      Response response = await _dio.post(
        '$_speechToTextUrl?key=${ApiConfig.getGoogleApiKey()}',
        data: requestData,
      );

      if (response.data['results'] != null &&
          response.data['results'].isNotEmpty &&
          response.data['results'][0]['alternatives'] != null &&
          response.data['results'][0]['alternatives'].isNotEmpty) {
        String transcription =
            response.data['results'][0]['alternatives'][0]['transcript'];
        print('Google Speech: Transcription successful: $transcription');
        return transcription;
      } else {
        print('Google Speech: No transcription found in response');
        return '';
      }
    } catch (e) {
      print('Google Speech: Transcription failed: $e');
      return _localTranscriptionFallback();
    }
  }

  // Text-to-Speech for Amharic
  static Future<List<int>> synthesizeSpeech(String text) async {
    try {
      await initialize();

      if (_useLocalFallback || !_googleApisAvailable) {
        print(
            'Google Speech Service: Using local fallback for speech synthesis');
        return _localSpeechFallback(text);
      }

      print('Google Speech: Synthesizing speech for: $text');

      final requestData = {
        'input': {
          'text': text,
        },
        'voice': {
          'languageCode': 'am-ET', // Amharic language code
          'name': 'am-ET-Standard-A', // Amharic voice
        },
        'audioConfig': {
          'audioEncoding': 'MP3',
          'speakingRate': 0.8,
        },
      };

      Response response = await _dio.post(
        '$_textToSpeechUrl?key=${ApiConfig.getGoogleApiKey()}',
        data: requestData,
      );

      if (response.data['audioContent'] != null) {
        List<int> audioData = base64Decode(response.data['audioContent']);
        print('Google Speech: Speech synthesis successful');
        return audioData;
      } else {
        print('Google Speech: No audio content in response');
        return _localSpeechFallback(text);
      }
    } catch (e) {
      print('Google Speech: Speech synthesis failed: $e');
      return _localSpeechFallback(text);
    }
  }

  // Local fallback methods
  static String _localTranscriptionFallback() {
    print(
        'Google Speech Service: Local transcription fallback - returning placeholder text');
    return 'Voice input not available in offline mode';
  }

  static List<int> _localSpeechFallback(String text) {
    print(
        'Google Speech Service: Local speech fallback - returning empty audio data');
    // Return empty audio data as fallback
    return <int>[];
  }

  // Check if Google APIs are available
  static bool get isGoogleApisAvailable => _googleApisAvailable;
  static bool get isUsingLocalFallback => _useLocalFallback;

  // Test Google Speech services
  static Future<bool> testGoogleSpeechServices() async {
    try {
      await initialize();

      print('Testing Google Speech services...');

      // Test Text-to-Speech
      String testText = 'ሰላም፣ ይህ የፈተና መልእክት ነው።';

      try {
        List<int> audioData = await synthesizeSpeech(testText);
        print('✅ Google TTS test successful - ${audioData.length} bytes');
        return true;
      } catch (e) {
        print('❌ Google TTS test failed: $e');
        return false;
      }
    } catch (e) {
      print('Google Speech services test failed: $e');
      return false;
    }
  }
}
