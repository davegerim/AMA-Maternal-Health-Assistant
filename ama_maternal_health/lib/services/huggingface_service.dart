import 'package:dio/dio.dart';
import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'ai_voice_service.dart';
import 'audio_manager.dart';

class HuggingFaceService {
  static final Dio _dio = Dio();
  static bool _isInitialized = false;

  // Hugging Face API Configuration
  static const String _baseUrl = 'https://api-inference.huggingface.co/models';
  // TODO: Load from environment variables or secure storage
  // For now, this should be configured through flutter_dotenv or similar
  static const String _apiToken = String.fromEnvironment('HUGGINGFACE_API_TOKEN', defaultValue: '');

  // Model endpoints - Using more reliable models
  static const String _whisperModel =
      'openai/whisper-base'; // For speech-to-text
  static const String _textGenerationModel =
      'microsoft/DialoGPT-medium'; // For text generation (more reliable than GPT-2)
  static const String _medicalModel =
      'microsoft/DialoGPT-medium'; // For medical responses

  static Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      print('HuggingFace Service: Initializing...');

      // Configure Dio with Hugging Face headers
      _dio.options.headers['Authorization'] = 'Bearer $_apiToken';
      _dio.options.headers['Content-Type'] = 'application/json';
      _dio.options.connectTimeout = const Duration(seconds: 30);
      _dio.options.receiveTimeout = const Duration(seconds: 30);

      _isInitialized = true;
      print('HuggingFace Service: Initialized successfully');
    } catch (e) {
      print('HuggingFace Service: Initialization failed: $e');
      _isInitialized = true; // Mark as initialized to prevent retries
    }
  }

  // Speech-to-Text using Whisper
  static Future<String> transcribeAudio(List<int> audioData) async {
    try {
      await initialize();

      print('HuggingFace: Transcribing audio with Whisper...');

      // Convert audio to base64
      String audioBase64 = base64Encode(audioData);

      final requestData = {
        'inputs': audioBase64,
        'parameters': {
          'task': 'automatic-speech-recognition',
          'language': 'en', // Use English for better compatibility
        }
      };

      Response response = await _dio.post(
        '$_baseUrl/$_whisperModel',
        data: requestData,
      );

      if (response.data != null && response.data['text'] != null) {
        String transcription = response.data['text'].toString().trim();
        print('HuggingFace: Transcription successful: $transcription');
        return transcription;
      } else {
        print('HuggingFace: No transcription found in response');
        return '';
      }
    } catch (e) {
      print('HuggingFace: Transcription failed: $e');
      throw Exception('Speech-to-Text failed: $e');
    }
  }

  // Text Generation - Using GPT-2 for reliable responses
  static Future<String> generateResponse(String userInput) async {
    try {
      await initialize();

      print('HuggingFace: Generating response with GPT-2...');

      // Create a medical context prompt
      String prompt = '''
As a maternal health assistant, provide helpful advice for this question: $userInput

Response:''';

      final requestData = {
        'inputs': prompt,
        'parameters': {
          'max_new_tokens': 150,
          'temperature': 0.7,
          'do_sample': true,
          'return_full_text': false,
          'pad_token_id': 50256,
        },
      };

      Response response = await _dio.post(
        '$_baseUrl/$_textGenerationModel',
        data: requestData,
      );

      if (response.data != null && response.data.isNotEmpty) {
        String generatedText =
            response.data[0]['generated_text'].toString().trim();

        // Clean up the response - remove the prompt part
        if (generatedText.contains('Response:')) {
          generatedText = generatedText.split('Response:').last.trim();
        }

        // Limit response length
        if (generatedText.length > 200) {
          generatedText = generatedText.substring(0, 200) + '...';
        }

        print('HuggingFace: Response generated successfully: $generatedText');
        return generatedText;
      } else {
        throw Exception('No response generated');
      }
    } catch (e) {
      print('HuggingFace: Text generation failed: $e');

      // Fallback to Addis Assistant API
      try {
        print('HuggingFace: Trying Addis Assistant API fallback...');
        String response =
            await AIVoiceService.generateMedicalResponse(userInput);
        return response;
      } catch (fallbackError) {
        print(
            'HuggingFace: Addis Assistant fallback also failed: $fallbackError');
        throw Exception('Text generation failed: $e');
      }
    }
  }

  // Text-to-Speech - Using device TTS instead of Hugging Face
  static Future<List<int>> synthesizeSpeech(String text) async {
    try {
      print('HuggingFace: Using device TTS for speech synthesis...');

      // Use device TTS instead of Hugging Face TTS
      await AudioManager.speak(text);

      // Return empty audio data since we're using device TTS
      print('HuggingFace: Speech synthesis via device TTS successful');
      return <int>[];
    } catch (e) {
      print('HuggingFace: Speech synthesis failed: $e');
      throw Exception('Text-to-Speech failed: $e');
    }
  }

  // Complete Speech-to-Speech pipeline
  static Future<List<int>> speechToSpeech(List<int> audioData) async {
    try {
      await initialize();

      print('HuggingFace: Starting speech-to-speech pipeline...');

      // Step 1: Transcribe audio to text
      String transcription = await transcribeAudio(audioData);

      if (transcription.isEmpty) {
        throw Exception('No transcription generated from audio');
      }

      print('HuggingFace: Transcription: $transcription');

      // Step 2: Generate AI response
      String aiResponse = await generateResponse(transcription);

      print('HuggingFace: AI Response: $aiResponse');

      // Step 3: Convert response to speech
      List<int> audioResponse = await synthesizeSpeech(aiResponse);

      print('HuggingFace: Speech-to-speech pipeline completed');
      return audioResponse;
    } catch (e) {
      print('HuggingFace: Speech-to-speech failed: $e');
      throw Exception('Speech-to-Speech failed: $e');
    }
  }

  // Test Hugging Face services
  static Future<bool> testHuggingFaceServices() async {
    try {
      await initialize();

      print('Testing Hugging Face services...');

      // Test API connection first
      try {
        bool connectionSuccess = await testApiConnection();
        if (connectionSuccess) {
          print('✅ Hugging Face API connection successful');

          // Test text generation
          try {
            String testResponse = await generateResponse('Hello, how are you?');
            print('✅ Text generation test successful: $testResponse');
            return true;
          } catch (e) {
            print('❌ Text generation test failed: $e');
          }
        } else {
          print('❌ Hugging Face API connection failed');
        }
      } catch (e) {
        print('❌ API connection test failed: $e');
      }

      return false;
    } catch (e) {
      print('Hugging Face services test failed: $e');
      return false;
    }
  }

  // Test API connection
  static Future<bool> testApiConnection() async {
    try {
      await initialize();

      print('Testing Hugging Face API connection...');

      // Simple test request
      Response response = await _dio.get(
        'https://api-inference.huggingface.co/models/microsoft/DialoGPT-medium',
        options: Options(
          headers: {'Authorization': 'Bearer $_apiToken'},
        ),
      );

      print('✅ Hugging Face API connection successful');
      return true;
    } catch (e) {
      print('❌ Hugging Face API connection failed: $e');
      return false;
    }
  }

  // Get available models
  static List<String> getAvailableModels() {
    return [
      'Whisper Base - Speech-to-Text',
      'DialoGPT Medium - Text Generation',
      'Device TTS - Text-to-Speech',
    ];
  }

  // Save audio data to file
  static Future<String> saveAudioData(List<int> audioData) async {
    try {
      final directory = await getTemporaryDirectory();
      final path =
          '${directory.path}/huggingface_tts_${DateTime.now().millisecondsSinceEpoch}.wav';

      final audioFile = File(path);
      await audioFile.writeAsBytes(audioData);

      print('Audio data saved to: $path');
      return path;
    } catch (e) {
      print('Failed to save audio data: $e');
      rethrow;
    }
  }
}
