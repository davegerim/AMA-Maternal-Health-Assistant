import 'package:dio/dio.dart';
import 'dart:convert';
import 'dart:io';
import 'api_config.dart';

class AddisAssistantService {
  static final Dio _dio = Dio();
  static bool _initialized = false;

  static Future<void> initialize() async {
    if (_initialized) return;

    try {
      print('Addis Assistant Service: Starting initialization...');

      // Configure Dio with Addis Assistant API settings
      _dio.options.headers['X-API-Key'] = ApiConfig.getApiKey();
      _dio.options.headers['Content-Type'] = 'application/json';
      _dio.options.connectTimeout =
          Duration(seconds: ApiConfig.connectTimeoutSeconds);
      _dio.options.receiveTimeout =
          Duration(seconds: ApiConfig.receiveTimeoutSeconds);

      _initialized = true;
      print('Addis Assistant Service: Initialization completed successfully');
    } catch (e) {
      print('Addis Assistant Service: Failed to initialize: $e');
      rethrow;
    }
  }

  // Text Generation (Chat) using Addis Assistant API
  static Future<String> generateText(String prompt,
      {String language = 'am'}) async {
    try {
      await initialize();

      print('Addis Assistant: Generating text for: $prompt');

      final requestData = {
        'prompt': prompt,
        'target_language': language,
      };

      Response response = await _dio.post(
        '${ApiConfig.baseUrl}/chat_generate',
        data: requestData,
      );

      // Parse response according to Addis Assistant API format
      if (response.data == null || response.data['response_text'] == null) {
        throw Exception('Invalid response from Addis Assistant API');
      }

      final aiResponse = response.data['response_text'];
      print('Addis Assistant: Text generation successful');
      return aiResponse;
    } catch (e) {
      print('Addis Assistant text generation failed: $e');
      if (e is DioException) {
        print('  Status: ${e.response?.statusCode}');
        print('  Response: ${e.response?.data}');
      }
      rethrow;
    }
  }

  // Text-to-Speech using Addis Assistant API
  static Future<List<int>> generateSpeech(String text,
      {String language = 'am'}) async {
    try {
      await initialize();

      print('Addis Assistant: Generating speech for: $text');

      Response response = await _dio.post(
        '${ApiConfig.baseUrl}/audio',
        data: {
          'text': text,
          'language': language,
        },
        options: Options(responseType: ResponseType.json),
      );

      // Parse the response to get base64 audio data
      if (response.data == null || response.data['audio'] == null) {
        throw Exception('Invalid response format from Addis Assistant TTS');
      }

      String base64Audio = response.data['audio'];

      // Remove data URL prefix if present
      if (base64Audio.startsWith('data:audio/wav;base64,')) {
        base64Audio = base64Audio.substring('data:audio/wav;base64,'.length);
      }

      // Decode base64 to bytes
      List<int> audioData = base64Decode(base64Audio);
      print(
          'Addis Assistant: Speech generation successful, got ${audioData.length} bytes');
      return audioData;
    } catch (e) {
      print('Addis Assistant speech generation failed: $e');
      if (e is DioException) {
        print('  Status: ${e.response?.statusCode}');
        print('  Response: ${e.response?.data}');
      }
      rethrow;
    }
  }

  // Speech-to-Text using Addis Assistant API
  static Future<String> transcribeAudio(List<int> audioData,
      {String language = 'am'}) async {
    try {
      await initialize();

      print('Addis Assistant: Transcribing audio...');

      // According to Addis Assistant docs, use multipart/form-data for speech-to-text
      FormData formData = FormData.fromMap({
        'chat_audio_input': MultipartFile.fromBytes(
          audioData,
          filename: 'audio.wav',
        ),
        'request_data': jsonEncode({
          'target_language': language,
        }),
      });

      Response response = await _dio.post(
        '${ApiConfig.baseUrl}/chat_generate',
        data: formData,
      );

      // Parse response according to Addis Assistant API format
      final transcription =
          response.data['response_text']?.toString().trim() ?? '';
      print('Addis Assistant: Transcription successful: $transcription');
      return transcription;
    } catch (e) {
      print('Addis Assistant transcription failed: $e');
      if (e is DioException) {
        print('  Status: ${e.response?.statusCode}');
        print('  Response: ${e.response?.data}');
      }
      rethrow;
    }
  }

  // Complete Speech-to-Speech pipeline
  static Future<List<int>> speechToSpeech(List<int> audioData,
      {String language = 'am'}) async {
    try {
      await initialize();

      print('Addis Assistant: Starting speech-to-speech pipeline...');

      // Step 1: Transcribe audio to text
      String transcription =
          await transcribeAudio(audioData, language: language);
      print('Addis Assistant: Transcription completed: $transcription');

      if (transcription.isEmpty) {
        throw Exception('No transcription generated from audio');
      }

      // Step 2: Generate AI response
      String aiResponse = await generateText(transcription, language: language);
      print('Addis Assistant: AI response generated: $aiResponse');

      // Step 3: Convert response to speech
      List<int> audioResponse =
          await generateSpeech(aiResponse, language: language);
      print('Addis Assistant: Speech generation completed');

      return audioResponse;
    } catch (e) {
      print('Addis Assistant speech-to-speech failed: $e');
      rethrow;
    }
  }

  // Test API connectivity
  static Future<bool> testConnection() async {
    try {
      await initialize();

      print('Testing Addis Assistant API connection...');

      // Test basic text generation
      final requestData = {
        'prompt': 'Hello',
        'target_language': 'am',
      };

      Response response = await _dio.post(
        '${ApiConfig.baseUrl}/chat_generate',
        data: requestData,
        options: Options(
          sendTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
        ),
      );

      print(
          '✅ Addis Assistant API connection successful - Status: ${response.statusCode}');
      if (response.data != null && response.data['response_text'] != null) {
        print('✅ Response format is correct');
        return true;
      } else {
        print('❌ Invalid response format');
        return false;
      }
    } catch (e) {
      print('❌ Addis Assistant API connection failed: $e');
      if (e is DioException) {
        print('  Status: ${e.response?.statusCode}');
        print('  Response: ${e.response?.data}');

        // Provide specific error messages based on status code
        if (e.response?.statusCode == 401) {
          print('❌ Authentication failed - Invalid API key');
        } else if (e.response?.statusCode == 404) {
          print('❌ Endpoint not found - API endpoint may have changed');
        } else if (e.response?.statusCode == 403) {
          print(
              '❌ Access forbidden - API key may not have required permissions');
        } else if (e.response?.statusCode == 429) {
          print('❌ Rate limit exceeded - Too many requests');
        } else if (e.response?.statusCode == 500) {
          print('❌ Server error - Addis Assistant API is experiencing issues');
        }
      }
      return false;
    }
  }

  // Test TTS functionality
  static Future<bool> testTTS() async {
    try {
      await initialize();

      print('Testing Addis Assistant TTS...');

      String testText = 'ሰላም፣ ይህ የፈተና መልእክት ነው።';

      Response response = await _dio.post(
        '${ApiConfig.baseUrl}/audio',
        data: {
          'text': testText,
          'language': 'am',
        },
        options: Options(
          responseType: ResponseType.json,
          sendTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
        ),
      );

      print(
          '✅ Addis Assistant TTS successful - Status: ${response.statusCode}');
      if (response.data != null && response.data['audio'] != null) {
        String base64Audio = response.data['audio'];
        if (base64Audio.startsWith('data:audio/wav;base64,')) {
          base64Audio = base64Audio.substring('data:audio/wav;base64,'.length);
        }
        List<int> audioData = base64Decode(base64Audio);
        print('✅ TTS returned ${audioData.length} bytes of audio data');
        return true;
      } else {
        print('❌ TTS returned invalid response format');
        return false;
      }
    } catch (e) {
      print('❌ Addis Assistant TTS failed: $e');
      if (e is DioException) {
        print('  Status: ${e.response?.statusCode}');
        print('  Response: ${e.response?.data}');
      }
      return false;
    }
  }

  // Generate maternal health specific response
  static Future<String> generateMaternalHealthResponse(String userInput,
      {String language = 'am'}) async {
    try {
      await initialize();

      // Create a context-aware prompt for maternal health
      String prompt = '''
You are an AI maternal health assistant for Ethiopian women. 
Please provide a helpful, concise response to this question about pregnancy and maternal health: "$userInput"

Provide practical, medical advice in a caring tone. Keep the response under 100 words and focus on being helpful and informative.
Respond in ${language == 'am' ? 'Amharic (አማርኛ)' : 'English'}.
''';

      return await generateText(prompt, language: language);
    } catch (e) {
      print('Maternal health response generation failed: $e');
      rethrow;
    }
  }

  // Check if service is available
  static bool get isAvailable => _initialized;
}
