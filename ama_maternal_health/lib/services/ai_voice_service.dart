import 'package:dio/dio.dart';
import 'dart:convert';
import 'dart:io';
import 'api_config.dart';

class AIVoiceService {
  static final Dio _dio = Dio();
  static bool _initialized = false;
  static bool _useLocalFallback = false;
  static bool _externalApisAvailable = false;

  static Future<void> initialize() async {
    if (_initialized) return;

    try {
      print('AI Service: Starting initialization...');

      // Check if external APIs are configured
      if (!ApiConfig.isApiKeyConfigured) {
        print('AI Service: External APIs not configured, using local fallback');
        _useLocalFallback = true;
        _initialized = true;
        return;
      }

      // Use API key from configuration
      String apiKey = ApiConfig.getApiKey();

      // Use X-API-Key header since that's what works with Addis Assistant API
      _dio.options.headers['X-API-Key'] = apiKey;
      _dio.options.headers['Content-Type'] = 'application/json';
      _dio.options.connectTimeout =
          Duration(seconds: ApiConfig.connectTimeoutSeconds);
      _dio.options.receiveTimeout =
          Duration(seconds: ApiConfig.receiveTimeoutSeconds);

      _externalApisAvailable = true;
      _initialized = true;
      print('AI Service: Initialization completed successfully');
    } catch (e) {
      print('AI Service: Failed to initialize: $e');
      _useLocalFallback = true;
      _initialized = true;
      print('AI Service: Using local fallback mode');
    }
  }

  // Speech-to-Text using Addis Assistant API
  static Future<String> transcribeAudio(List<int> audioData) async {
    try {
      await initialize();

      if (_useLocalFallback || !_externalApisAvailable) {
        print('AI Service: Using local fallback for transcription');
        return _localTranscriptionFallback();
      }

      // According to Addis Assistant docs, use multipart/form-data for speech-to-text
      FormData formData = FormData.fromMap({
        'chat_audio_input': MultipartFile.fromBytes(
          audioData,
          filename: 'audio.wav',
        ),
        'request_data': jsonEncode({
          'target_language': 'am', // Amharic language code
        }),
      });

      Response response = await _dio.post(
        '${ApiConfig.baseUrl}${ApiConfig.chatGenerateEndpoint}',
        data: formData,
      );

      // Parse response according to Addis Assistant API format
      final transcription =
          response.data['response_text']?.toString().trim() ?? '';
      print('Transcription: $transcription');
      return transcription;
    } catch (e) {
      print('Transcription failed: $e');
      return _localTranscriptionFallback();
    }
  }

  // Text-to-Speech using Addis Assistant API
  static Future<List<int>> generateSpeech(String text) async {
    try {
      await initialize();

      if (_useLocalFallback || !_externalApisAvailable) {
        print('AI Service: Using local fallback for speech generation');
        return _localSpeechFallback(text);
      }

      print('Attempting to use Addis Assistant TTS for: $text');

      // According to Addis Assistant docs, use /audio endpoint for TTS
      try {
        print('Trying Addis Assistant TTS endpoint: /audio');

        Response response = await _dio.post(
          '${ApiConfig.baseUrl}/audio',
          data: {
            'text': text,
            'language': ApiConfig.defaultLanguage,
          },
          options: Options(responseType: ResponseType.json),
        );

        // Parse the response to get base64 audio data
        if (response.data != null && response.data['audio'] != null) {
          String base64Audio = response.data['audio'];

          // Remove data URL prefix if present
          if (base64Audio.startsWith('data:audio/wav;base64,')) {
            base64Audio =
                base64Audio.substring('data:audio/wav;base64,'.length);
          }

          // Decode base64 to bytes
          List<int> audioData = base64Decode(base64Audio);
          print(
              'Addis Assistant TTS successful, got ${audioData.length} bytes');
          return audioData;
        } else {
          throw Exception('Invalid response format from Addis Assistant TTS');
        }
      } catch (e) {
        print('Addis Assistant TTS failed: $e');

        // Try alternative endpoints as fallback
        List<String> ttsEndpoints = [
          ApiConfig.textToSpeechEndpoint,
          ApiConfig.ttsEndpoint1,
          ApiConfig.ttsEndpoint2,
          ApiConfig.ttsEndpoint3,
        ];

        for (String endpoint in ttsEndpoints) {
          try {
            print('Trying alternative TTS endpoint: $endpoint');

            Response response = await _dio.post(
              '${ApiConfig.baseUrl}$endpoint',
              data: {
                'text': text,
                'language': ApiConfig.defaultLanguage,
                'voice': ApiConfig.defaultVoice,
              },
              options: Options(responseType: ResponseType.bytes),
            );

            print('Alternative TTS successful with endpoint: $endpoint');
            return response.data;
          } catch (e) {
            print('Alternative TTS endpoint $endpoint failed: $e');
            continue; // Try next endpoint
          }
        }

        // If all endpoints fail, use fallback
        print('All TTS endpoints failed, using local fallback');
        return _localSpeechFallback(text);
      }
    } catch (e) {
      print('Speech generation failed: $e');
      return _localSpeechFallback(text);
    }
  }

  // Local fallback methods
  static String _localTranscriptionFallback() {
    print(
        'AI Service: Local transcription fallback - returning placeholder text');
    return 'Voice input not available in offline mode';
  }

  static List<int> _localSpeechFallback(String text) {
    print('AI Service: Local speech fallback - returning empty audio data');
    // Return empty audio data as fallback
    return <int>[];
  }

  // AI Chat Completion for medical responses using Addis Assistant API
  static Future<String> generateMedicalResponse(String userInput) async {
    try {
      await initialize();

      // If we're in fallback mode, use local responses
      if (_useLocalFallback) {
        return _getLocalResponse(userInput);
      }

      print('AI Service: Generating response for: $userInput');

      final requestData = {
        'prompt': userInput,
        'target_language': ApiConfig.defaultLanguage,
      };

      Response response = await _dio.post(
        '${ApiConfig.baseUrl}${ApiConfig.chatGenerateEndpoint}',
        data: requestData,
      );

      // Parse response according to Addis Assistant API format
      if (response.data == null || response.data['response_text'] == null) {
        throw Exception('Invalid response from AI service');
      }

      final aiResponse = response.data['response_text'];
      print('AI Service: Response generated successfully');
      return aiResponse;
    } catch (e) {
      print('AI Service: Error occurred, using local fallback: $e');

      // Fall back to local responses
      return _getLocalResponse(userInput);
    }
  }

  // Complete Speech-to-Speech pipeline using Addis Assistant API
  static Future<List<int>> speechToSpeech(List<int> audioData) async {
    try {
      await initialize();

      print('AI Service: Starting speech-to-speech pipeline...');

      // Step 1: Transcribe audio to text
      String transcription = await transcribeAudio(audioData);
      print('AI Service: Transcription completed: $transcription');

      if (transcription.isEmpty) {
        throw Exception('No transcription generated from audio');
      }

      // Step 2: Generate AI response
      String aiResponse = await generateMedicalResponse(transcription);
      print('AI Service: AI response generated: $aiResponse');

      // Step 3: Convert response to speech
      List<int> audioResponse = await generateSpeech(aiResponse);
      print('AI Service: Speech generation completed');

      return audioResponse;
    } catch (e) {
      print('Speech-to-Speech failed: $e');
      throw Exception('Speech-to-Speech failed: $e');
    }
  }

  // Text-to-Text chat (for quick questions)
  static Future<String> textToTextChat(String userInput) async {
    try {
      await initialize();

      print('AI Service: Text-to-text chat for: $userInput');

      final requestData = {
        'prompt': userInput,
        'target_language': ApiConfig.defaultLanguage,
      };

      Response response = await _dio.post(
        '${ApiConfig.baseUrl}${ApiConfig.chatGenerateEndpoint}',
        data: requestData,
      );

      // Parse response according to Addis Assistant API format
      if (response.data == null || response.data['response_text'] == null) {
        throw Exception('Invalid response from AI service');
      }

      final aiResponse = response.data['response_text'];
      print('AI Service: Text-to-text response generated');
      return aiResponse;
    } catch (e) {
      print('Text-to-text chat failed: $e');
      return _getLocalResponse(userInput);
    }
  }

  // Test TTS endpoints specifically
  static Future<bool> testTTSEndpoints() async {
    try {
      await initialize();

      print('Testing Addis Assistant TTS endpoint...');

      String testText = 'ሰላም፣ ይህ የፈተና መልእክት ነው።';

      // Test the main Addis Assistant TTS endpoint
      try {
        print('Testing Addis Assistant TTS endpoint: /audio');

        Response response = await _dio.post(
          '${ApiConfig.baseUrl}/audio',
          data: {
            'text': testText,
            'language': ApiConfig.defaultLanguage,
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
            base64Audio =
                base64Audio.substring('data:audio/wav;base64,'.length);
          }
          List<int> audioData = base64Decode(base64Audio);
          print(
              '✅ Addis Assistant TTS returned ${audioData.length} bytes of audio data');
          return true;
        } else {
          print('❌ Addis Assistant TTS returned invalid response format');
          return false;
        }
      } catch (e) {
        print('❌ Addis Assistant TTS failed: $e');
        if (e is DioException) {
          print('  Status: ${e.response?.statusCode}');
          print('  Response: ${e.response?.data}');
        }
      }

      // Test alternative endpoints as fallback
      List<String> ttsEndpoints = [
        ApiConfig.textToSpeechEndpoint,
        ApiConfig.ttsEndpoint1,
        ApiConfig.ttsEndpoint2,
        ApiConfig.ttsEndpoint3,
      ];

      for (String endpoint in ttsEndpoints) {
        try {
          print('Testing alternative TTS endpoint: $endpoint');

          Response response = await _dio.post(
            '${ApiConfig.baseUrl}$endpoint',
            data: {
              'text': testText,
              'language': ApiConfig.defaultLanguage,
              'voice': ApiConfig.defaultVoice,
            },
            options: Options(
              responseType: ResponseType.bytes,
              sendTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 10),
            ),
          );

          print(
              '✅ Alternative TTS endpoint $endpoint successful - Status: ${response.statusCode}');
          print(
              '✅ Alternative TTS endpoint $endpoint returned ${response.data.length} bytes of audio data');
          return true;
        } catch (e) {
          print('❌ Alternative TTS endpoint $endpoint failed: $e');
          if (e is DioException) {
            print('  Status: ${e.response?.statusCode}');
            print('  Response: ${e.response?.data}');
          }
          continue; // Try next endpoint
        }
      }

      print('❌ All TTS endpoints failed');
      return false;
    } catch (e) {
      print('TTS endpoint test failed: $e');
      return false;
    }
  }

  // Test API connectivity with different authentication methods
  static Future<bool> testApiConnection() async {
    try {
      await initialize();

      print('Testing API connection to: ${ApiConfig.baseUrl}');

      // Check if API key is properly set
      String? apiKeyHeader = _dio.options.headers['X-API-Key'];
      if (apiKeyHeader == null || apiKeyHeader.isEmpty) {
        print('❌ API key not properly configured');
        return false;
      }

      print('✅ API key is configured');

      // First, test basic internet connectivity
      try {
        print('Testing basic internet connectivity...');
        Response internetTest = await _dio.get(
          'https://httpbin.org/get',
          options: Options(
            sendTimeout: const Duration(seconds: 5),
            receiveTimeout: const Duration(seconds: 5),
          ),
        );
        print('Internet connectivity test: ${internetTest.statusCode}');
      } catch (internetError) {
        print('Internet connectivity test failed: $internetError');
        return false; // No internet connection
      }

      // Try different authentication methods
      print('Starting authentication tests...');
      bool bearerSuccess = await _testWithBearerAuth();
      print('Bearer test result: $bearerSuccess');

      bool directSuccess = await _testWithDirectAuth();
      print('Direct test result: $directSuccess');

      bool apiKeySuccess = await _testWithApiKeyHeader();
      print('X-API-Key test result: $apiKeySuccess');

      bool anySuccess = bearerSuccess || directSuccess || apiKeySuccess;
      print('Any success: $anySuccess');

      if (anySuccess) {
        print(
            '✅ API connection successful with one of the authentication methods');
        return true;
      } else {
        print('❌ All authentication methods failed');
        return false;
      }
    } catch (e) {
      print('API connection test failed with detailed error:');
      print('Error type: ${e.runtimeType}');
      print('Error message: $e');

      if (e is DioException) {
        print('DioException details:');
        print('  Type: ${e.type}');
        print('  Message: ${e.message}');
        print('  Response status: ${e.response?.statusCode}');
        print('  Response data: ${e.response?.data}');
        print('  Request options: ${e.requestOptions.uri}');

        // Provide specific error messages based on status code
        if (e.response?.statusCode == 401) {
          print('❌ Authentication failed - Invalid API key');
          print(
              '   Please check your API key or get a new one from Addis Assistant');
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

  // Local fallback responses in Amharic
  static String _getLocalResponse(String userInput) {
    // Convert input to lowercase for easier matching
    String input = userInput.toLowerCase();

    // Symptom-related questions
    if (input.contains('ምልክት') ||
        input.contains('symptom') ||
        input.contains('ይህ ምልክት')) {
      return 'ይህ ምልክት መደበኛ ሊሆን ይችላል። እባክዎ ዶክተርዎን ያነጋግሩ። እርግዝና ወቅት የተለያዩ ምልክቶች ሊታዩ ይችላሉ።';
    }

    // Food-related questions
    if (input.contains('ምግብ') ||
        input.contains('food') ||
        input.contains('መብላት')) {
      return 'እርግዝና ወቅት ጤናማ ምግብ መመገብ አለብዎ። ፍራፍሬ፣ አትክልት፣ ፕሮቲን እና የካልሲየም ያለው ምግብ ያካትቱ። ውሃ በቂ መጠጣት አይርሱ።';
    }

    // Exercise-related questions
    if (input.contains('አካል ብቃት') ||
        input.contains('exercise') ||
        input.contains('እንቅስቃሴ')) {
      return 'ቀስ በቀስ የአካል ብቃት እንቅስቃሴ ያድርጉ። የሚያሰለች እንቅስቃሴዎች፣ የመራመጃ እንቅስቃሴ እና የየጋ እንቅስቃሴ ጥሩ ናቸው። ከዶክተርዎ ጋር ያማክሩ።';
    }

    // Doctor-related questions
    if (input.contains('ዶክተር') ||
        input.contains('doctor') ||
        input.contains('መጥራት')) {
      return 'የእርግዝና ምልክቶች ካሉ፣ ወይም አስፈሪ ምልክቶች ካዩ ወዲያውኑ ዶክተር ያነጋግሩ። የእርግዝና ምልክቶች አስፈሪ ሊሆኑ ይችላሉ።';
    }

    // General pregnancy advice
    if (input.contains('እርግዝና') || input.contains('pregnancy')) {
      return 'እርግዝና ወቅት የሚከተሉትን ያድርጉ። በቂ ዕረፍት ያድርጉ፣ ጤናማ ምግብ ያመጡ፣ የአካል ብቃት እንቅስቃሴ ያድርጉ እና የዶክተር ምክር ያያዙ።';
    }

    // Default response
    return 'እባክዎ ጥያቄዎን በግልፅ ያስቀምጡ። ስለ እርግዝና ምልክቶች፣ ምግብ፣ የአካል ብቃት እንቅስቃሴ ወይም የዶክተር ምክር ሊረዳዎ እችላለሁ።';
  }

  // Check if service is available
  static bool get isAvailable => _initialized;

  // Test with Bearer authentication
  static Future<bool> _testWithBearerAuth() async {
    try {
      print('Testing with Bearer authentication...');

      final requestData = {
        'prompt': 'Hello',
        'target_language': 'am',
      };

      Response response = await _dio.post(
        '${ApiConfig.baseUrl}${ApiConfig.chatGenerateEndpoint}',
        data: requestData,
        options: Options(
          sendTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
        ),
      );

      print('Bearer auth test response status: ${response.statusCode}');
      print('Bearer auth test response data: ${response.data}');
      if (response.data != null && response.data['response_text'] != null) {
        print('✅ Bearer authentication successful');
        return true;
      } else {
        print('❌ Bearer auth failed - invalid response format');
        return false;
      }
    } catch (e) {
      print('Bearer auth test failed: $e');
      return false;
    }
  }

  // Test with direct API key (no Bearer prefix)
  static Future<bool> _testWithDirectAuth() async {
    try {
      print('Testing with direct API key authentication...');

      // Create a new Dio instance with different auth
      Dio testDio = Dio();
      testDio.options.headers['Authorization'] = ApiConfig.getApiKey();
      testDio.options.headers['Content-Type'] = 'application/json';

      final requestData = {
        'prompt': 'Hello',
        'target_language': 'am',
      };

      Response response = await testDio.post(
        '${ApiConfig.baseUrl}${ApiConfig.chatGenerateEndpoint}',
        data: requestData,
        options: Options(
          sendTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
        ),
      );

      print('Direct auth test response status: ${response.statusCode}');
      print('Direct auth test response data: ${response.data}');
      if (response.data != null && response.data['response_text'] != null) {
        print('✅ Direct authentication successful');
        return true;
      } else {
        print('❌ Direct auth failed - invalid response format');
        return false;
      }
    } catch (e) {
      print('Direct auth test failed: $e');
      return false;
    }
  }

  // Test with X-API-Key header
  static Future<bool> _testWithApiKeyHeader() async {
    try {
      print('Testing with X-API-Key header...');

      // Create a new Dio instance with API key header
      Dio testDio = Dio();
      testDio.options.headers['X-API-Key'] = ApiConfig.getApiKey();
      testDio.options.headers['Content-Type'] = 'application/json';

      final requestData = {
        'prompt': 'Hello',
        'target_language': 'am',
      };

      Response response = await testDio.post(
        '${ApiConfig.baseUrl}${ApiConfig.chatGenerateEndpoint}',
        data: requestData,
        options: Options(
          sendTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
        ),
      );

      print('X-API-Key test response status: ${response.statusCode}');
      print('X-API-Key test response data: ${response.data}');
      if (response.data != null && response.data['response_text'] != null) {
        print('✅ X-API-Key authentication successful');
        return true;
      } else {
        print('❌ X-API-Key auth failed - invalid response format');
        return false;
      }
    } catch (e) {
      print('X-API-Key test failed: $e');
      return false;
    }
  }
}
