import 'package:flutter_tts/flutter_tts.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:io';
import '../services/ai_voice_service.dart';
import '../services/addis_assistant_service.dart';
import '../services/google_speech_service.dart';
import '../services/huggingface_service.dart';
import '../services/web_tts_service.dart';

class AudioManager {
  static final FlutterTts _flutterTts = FlutterTts();
  static final AudioPlayer _player = AudioPlayer();
  static bool _isInitialized = false;

  static Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      // Request microphone permission
      PermissionStatus status = await Permission.microphone.request();
      if (!status.isGranted) {
        print('Microphone permission not granted, but continuing...');
      }

      // Initialize TTS with basic settings first
      await _flutterTts.setLanguage('en-US');
      await _flutterTts.setSpeechRate(0.5);
      await _flutterTts.setVolume(1.0);
      await _flutterTts.setPitch(1.0);

      // Test TTS functionality
      var testResult = await _flutterTts.speak('Test');
      print('TTS initialization test result: $testResult');

      // Get available languages
      var languages = await _flutterTts.getLanguages;
      print('Available TTS languages: $languages');

      // Check if Amharic is available
      bool hasAmharic = false;
      if (languages != null) {
        for (var lang in languages) {
          if (lang.toString().toLowerCase().contains('am') ||
              lang.toString().toLowerCase().contains('amharic')) {
            hasAmharic = true;
            print('Found Amharic language: $lang');
            break;
          }
        }
      }

      if (hasAmharic) {
        try {
          await _flutterTts.setLanguage('am-ET');
          print('Amharic TTS language set successfully');
        } catch (e) {
          print('Failed to set Amharic language: $e');
          await _flutterTts.setLanguage('en-US');
        }
      } else {
        print('Amharic not available in TTS languages');
        await _flutterTts.setLanguage('en-US');
      }

      _isInitialized = true;
      print('Audio Manager initialized successfully');
    } catch (e) {
      print('Failed to initialize Audio Manager: $e');
      // Don't rethrow - allow app to continue without audio
      _isInitialized = true;
    }
  }

  static Future<void> speak(String text) async {
    try {
      // Ensure initialization
      if (!_isInitialized) {
        await initialize();
      }

      print('Attempting to speak: $text');

      // Check if text is in Amharic (contains Amharic characters)
      bool isAmharic = _containsAmharic(text);

      if (isAmharic) {
        print('Text is in Amharic, trying Web TTS first');

        // Try Web TTS first for Amharic
        try {
          await WebTTSService.speak(text, language: 'am-ET');
          print('Web TTS for Amharic completed');
          return;
        } catch (webError) {
          print('Web TTS failed for Amharic: $webError');
        }

        // Fallback to device TTS
        print('Falling back to device TTS for Amharic');
        await _speakWithDeviceTTS(text);
      } else {
        print('Text is in English, using device TTS');
        await _speakWithDeviceTTS(text);
      }
    } catch (e) {
      print('Failed to speak: $e');
    }
  }

  // Use Addis Assistant API for Amharic text-to-speech
  static Future<void> _speakWithAddisAssistant(String amharicText) async {
    try {
      print('Generating speech with Addis Assistant API for: $amharicText');

      // Generate speech using Addis Assistant API
      List<int> audioData = await AddisAssistantService.generateSpeech(amharicText);

      // Check if we got valid audio data
      if (audioData.isEmpty) {
        print(
            'Addis Assistant returned empty audio data, using device TTS fallback');
        // Try to use device TTS with Amharic text (might work on some devices)
        await _speakWithDeviceTTS(amharicText);
        return;
      }

      // Play the generated audio
      await playAddisAssistantAudio(audioData);

      print('Successfully played Amharic speech from Addis Assistant API');
    } catch (e) {
      print('Addis Assistant speech failed: $e');
      // Try device TTS with Amharic text first
      try {
        print('Trying device TTS with Amharic text');
        await _speakWithDeviceTTS(amharicText);
      } catch (deviceError) {
        print('Device TTS with Amharic failed: $deviceError');
        // Final fallback to English
        await _speakWithDeviceTTS(
            'I am sorry, I could not speak in Amharic. Please try again.');
      }
    }
  }

  // Try Hugging Face TTS first, then fallback methods for Amharic speech
  static Future<void> _speakAmharicWithHuggingFaceFallback(
      String amharicText) async {
    try {
      print('Attempting Amharic speech with Hugging Face TTS first...');

      // Method 1: Try Hugging Face TTS
      try {
        print('Method 1: Trying Hugging Face TTS...');
        List<int> audioData =
            await HuggingFaceService.synthesizeSpeech(amharicText);
        await playHuggingFaceAudio(audioData);
        print('✅ Hugging Face TTS successful');
        return; // Success, exit early
      } catch (e) {
        print('Method 1 failed: $e');
      }

      // Method 2: Try Google Cloud TTS
      try {
        print('Method 2: Trying Google Cloud TTS...');
        await _speakAmharicWithGoogleFallback(amharicText);
        return; // Success, exit early
      } catch (e) {
        print('Method 2 failed: $e');
      }

      // Method 3: Try device TTS with Amharic language
      try {
        print('Method 3: Trying device TTS with Amharic...');
        await _speakWithDeviceTTS(amharicText);
        return; // Success, exit early
      } catch (e) {
        print('Method 3 failed: $e');
      }

      // Method 4: Try with different Amharic language codes
      try {
        print('Method 4: Trying different Amharic language codes...');
        await _speakWithDeviceTTSAlternative(amharicText);
        return; // Success, exit early
      } catch (e) {
        print('Method 4 failed: $e');
      }

      // Method 5: Convert Amharic to English and speak
      print('Method 5: Converting Amharic to English for TTS...');
      String englishText = _convertAmharicToEnglish(amharicText);
      await _speakWithDeviceTTS(englishText);
    } catch (e) {
      print('All Amharic speech methods failed: $e');
      // Ultimate fallback
      try {
        await _speakWithDeviceTTS('Speech failed. Please try again.');
      } catch (finalError) {
        print('Even final fallback failed: $finalError');
      }
    }
  }

  // Try Google Cloud TTS first, then fallback methods for Amharic speech
  static Future<void> _speakAmharicWithGoogleFallback(
      String amharicText) async {
    try {
      print('Attempting Amharic speech with Google Cloud TTS first...');

      // Method 1: Try Google Cloud TTS
      try {
        print('Method 1: Trying Google Cloud TTS...');
        List<int> audioData =
            await GoogleSpeechService.synthesizeSpeech(amharicText);
        await playGoogleAudio(audioData);
        print('✅ Google Cloud TTS successful');
        return; // Success, exit early
      } catch (e) {
        print('Method 1 failed: $e');
      }

      // Method 2: Try Addis Assistant API (will fail - no TTS endpoint)
      try {
        print('Method 2: Trying Addis Assistant API...');
        await _speakWithAddisAssistant(amharicText);
        return; // Success, exit early
      } catch (e) {
        print('Method 2 failed: $e');
      }

      // Method 3: Try device TTS with Amharic language
      try {
        print('Method 3: Trying device TTS with Amharic...');
        await _speakWithDeviceTTS(amharicText);
        return; // Success, exit early
      } catch (e) {
        print('Method 3 failed: $e');
      }

      // Method 4: Try with different Amharic language codes
      try {
        print('Method 4: Trying different Amharic language codes...');
        await _speakWithDeviceTTSAlternative(amharicText);
        return; // Success, exit early
      } catch (e) {
        print('Method 4 failed: $e');
      }

      // Method 5: Convert Amharic to English and speak
      print('Method 5: Converting Amharic to English for TTS...');
      String englishText = _convertAmharicToEnglish(amharicText);
      await _speakWithDeviceTTS(englishText);
    } catch (e) {
      print('All Amharic speech methods failed: $e');
      // Ultimate fallback
      try {
        await _speakWithDeviceTTS('Speech failed. Please try again.');
      } catch (finalError) {
        print('Even final fallback failed: $finalError');
      }
    }
  }

  // Try multiple methods for Amharic speech
  static Future<void> _speakAmharicWithFallback(String amharicText) async {
    try {
      print('Attempting Amharic speech with multiple fallback methods...');

      // Method 1: Try Addis Assistant API first
      try {
        print('Method 1: Trying Addis Assistant API...');
        await _speakWithAddisAssistant(amharicText);
        return; // Success, exit early
      } catch (e) {
        print('Method 1 failed: $e');
      }

      // Method 2: Try device TTS with Amharic language
      try {
        print('Method 2: Trying device TTS with Amharic...');
        await _speakWithDeviceTTS(amharicText);
        return; // Success, exit early
      } catch (e) {
        print('Method 2 failed: $e');
      }

      // Method 3: Try with different Amharic language codes
      try {
        print('Method 3: Trying different Amharic language codes...');
        await _speakWithDeviceTTSAlternative(amharicText);
        return; // Success, exit early
      } catch (e) {
        print('Method 3 failed: $e');
      }

      // Method 4: Try speaking Amharic text in English
      print('Method 4: Converting Amharic to English for TTS...');
      String englishText = _convertAmharicToEnglish(amharicText);
      await _speakWithDeviceTTS(englishText);
    } catch (e) {
      print('All Amharic speech methods failed: $e');
      // Ultimate fallback
      try {
        await _speakWithDeviceTTS('Speech failed. Please try again.');
      } catch (finalError) {
        print('Even final fallback failed: $finalError');
      }
    }
  }

  // Try device TTS with alternative Amharic language codes
  static Future<void> _speakWithDeviceTTSAlternative(String amharicText) async {
    try {
      // Stop any current speech
      await _flutterTts.stop();

      // Try different Amharic language codes
      List<String> amharicCodes = ['am', 'am-ET', 'am_ET', 'amharic'];

      for (String langCode in amharicCodes) {
        try {
          print('Trying Amharic language code: $langCode');
          await _flutterTts.setLanguage(langCode);

          var result = await _flutterTts.speak(amharicText);
          if (result == 1) {
            print(
                'Successfully started speaking with language code: $langCode');
            return; // Success, exit early
          }
        } catch (e) {
          print('Failed with language code $langCode: $e');
          continue; // Try next language code
        }
      }

      // If all language codes failed, throw exception
      throw Exception('All Amharic language codes failed');
    } catch (e) {
      print('Alternative Amharic TTS failed: $e');
      rethrow;
    }
  }

  // Use device TTS for text-to-speech
  static Future<void> _speakWithDeviceTTS(String text) async {
    try {
      print('Using device TTS for: $text');

      // Stop any current speech
      await _flutterTts.stop();

      // Check if text is in Amharic
      bool isAmharic = _containsAmharic(text);

      if (isAmharic) {
        print('Text is in Amharic, attempting to speak with Amharic TTS');

        // Try multiple Amharic language codes
        List<String> amharicCodes = ['am-ET', 'am', 'amharic'];
        bool amharicSuccess = false;

        for (String langCode in amharicCodes) {
          try {
            print('Trying Amharic language code: $langCode');
            await _flutterTts.setLanguage(langCode);
            await _flutterTts.setSpeechRate(0.4); // Slower for better clarity
            await _flutterTts.setVolume(1.0);
            await _flutterTts.setPitch(1.0);

            var result = await _flutterTts.speak(text);
            print('Amharic TTS result with $langCode: $result');

            if (result == 1) {
              print('Successfully spoke Amharic text with $langCode');
              amharicSuccess = true;
              break;
            } else if (result == null) {
              print('Amharic TTS returned null result with $langCode');
            } else {
              print('Amharic TTS returned unexpected result: $result');
            }
          } catch (e) {
            print('Amharic TTS failed with $langCode: $e');
            continue;
          }
        }

        // If Amharic TTS failed, try to speak the text in English
        if (!amharicSuccess) {
          print('Amharic TTS failed, trying to speak text in English');
          try {
            await _flutterTts.setLanguage('en-US');
            await _flutterTts.setSpeechRate(0.5);
            await _flutterTts.setVolume(1.0);
            await _flutterTts.setPitch(1.0);

            // Try to speak the actual text, not a fallback message
            var result = await _flutterTts.speak(text);
            print('English TTS result for Amharic text: $result');

            if (result == 1) {
              print('Successfully spoke Amharic text using English TTS');
            } else if (result == null) {
              print('English TTS for Amharic text returned null result');
            } else {
              print('English TTS for Amharic text failed with result: $result');
            }
          } catch (e) {
            print('English TTS for Amharic text failed: $e');
          }
        }
      } else {
        // For English text, use English TTS directly
        try {
          await _flutterTts.setLanguage('en-US');
          await _flutterTts.setSpeechRate(0.5);
          await _flutterTts.setVolume(1.0);
          await _flutterTts.setPitch(1.0);

          var result = await _flutterTts.speak(text);
          print('English TTS speak result: $result');

          if (result == 1) {
            print('Successfully started speaking English text: $text');
          } else if (result == null) {
            print('English TTS returned null result');
          } else {
            print('Failed to start speaking English text, result: $result');
          }
        } catch (e) {
          print('English TTS failed: $e');
        }
      }
    } catch (e) {
      print('Device TTS failed: $e');
    }
  }

  // Check if text contains Amharic characters
  static bool _containsAmharic(String text) {
    // Amharic Unicode range: U+1200 to U+137F
    RegExp amharicRegex = RegExp(r'[\u1200-\u137F]');
    return amharicRegex.hasMatch(text);
  }

  // Convert common Amharic phrases to English for TTS fallback
  static String _convertAmharicToEnglish(String amharicText) {
    // Simple mapping of common Amharic phrases to English
    Map<String, String> translations = {
      'ሰላም': 'Hello',
      'እርግዝና': 'pregnancy',
      'ጤናማ': 'healthy',
      'ምግብ': 'food',
      'ውሃ': 'water',
      'ዶክተር': 'doctor',
      'አካል ብቃት': 'exercise',
      'ምልክት': 'symptom',
      'መደበኛ': 'normal',
      'እባክዎ': 'please',
      'ይቅርታ': 'sorry',
      'እንደገና': 'again',
      'ይሞክሩ': 'try',
      'አልሰማሁም': 'I did not hear',
      'ይንገሩኝ': 'tell me',
    };

    String englishText = amharicText;

    // Replace known Amharic words with English equivalents
    translations.forEach((amharic, english) {
      englishText = englishText.replaceAll(amharic, english);
    });

    // If no translations found, return a generic message
    if (englishText == amharicText) {
      return 'I am speaking in Amharic. Please listen carefully.';
    }

    return englishText;
  }

  static Future<void> stopSpeaking() async {
    try {
      await _flutterTts.stop();
      await _player.stop();
    } catch (e) {
      print('Failed to stop speaking: $e');
    }
  }

  static Future<void> playAudio(List<int> audioData) async {
    try {
      final directory = await getTemporaryDirectory();
      final path =
          '${directory.path}/ai_response_${DateTime.now().millisecondsSinceEpoch}.mp3';

      final audioFile = File(path);
      await audioFile.writeAsBytes(audioData);

      await _player.setFilePath(path);
      await _player.play();

      print('Playing audio response');
    } catch (e) {
      print('Failed to play audio: $e');
      // Fallback to TTS if audio playback fails
      rethrow;
    }
  }

  static Future<void> stopAudio() async {
    try {
      await _player.stop();
    } catch (e) {
      print('Failed to stop audio: $e');
    }
  }

  static bool get isPlaying => _player.playing;

  static Future<void> dispose() async {
    try {
      await _flutterTts.stop();
      await _player.dispose();
      _isInitialized = false;
    } catch (e) {
      print('Failed to dispose Audio Manager: $e');
    }
  }

  // New method to handle Hugging Face TTS audio responses
  static Future<void> playHuggingFaceAudio(List<int> audioData) async {
    try {
      final directory = await getTemporaryDirectory();
      final path =
          '${directory.path}/huggingface_tts_${DateTime.now().millisecondsSinceEpoch}.wav';

      final audioFile = File(path);
      await audioFile.writeAsBytes(audioData);

      await _player.setFilePath(path);
      await _player.play();

      print('Playing Hugging Face TTS audio response');
    } catch (e) {
      print('Failed to play Hugging Face TTS audio: $e');
      rethrow;
    }
  }

  // New method to handle Google Cloud TTS audio responses
  static Future<void> playGoogleAudio(List<int> audioData) async {
    try {
      final directory = await getTemporaryDirectory();
      final path =
          '${directory.path}/google_tts_${DateTime.now().millisecondsSinceEpoch}.mp3';

      final audioFile = File(path);
      await audioFile.writeAsBytes(audioData);

      await _player.setFilePath(path);
      await _player.play();

      print('Playing Google Cloud TTS audio response');
    } catch (e) {
      print('Failed to play Google TTS audio: $e');
      rethrow;
    }
  }

  // New method to handle Addis Assistant API audio responses
  static Future<void> playAddisAssistantAudio(List<int> audioData) async {
    try {
      final directory = await getTemporaryDirectory();
      final path =
          '${directory.path}/addis_assistant_${DateTime.now().millisecondsSinceEpoch}.wav';

      final audioFile = File(path);
      await audioFile.writeAsBytes(audioData);

      await _player.setFilePath(path);
      await _player.play();

      print('Playing Addis Assistant audio response');
    } catch (e) {
      print('Failed to play Addis Assistant audio: $e');
      rethrow;
    }
  }

  // Test method to verify TTS is working
  static Future<void> testSpeech() async {
    try {
      print('=== Starting Speech Test ===');

      // Ensure initialization
      if (!_isInitialized) {
        await initialize();
      }

      // Test basic TTS functionality
      print('Testing basic TTS functionality...');
      var testResult = await _flutterTts.speak('Test');
      print('Basic TTS test result: $testResult');

      // Test English speech
      print('Testing English speech...');
      await speak('Hello, this is a test message in English.');

      // Wait a bit, then test Amharic speech
      await Future.delayed(const Duration(seconds: 3));
      print('Testing Amharic speech...');
      await speak('ሰላም፣ ይህ የፈተና መልእክት ነው። እርግዝና ወቅት ጤናማ ምግብ መመገብ አለብዎ።');

      print('=== Speech Test Completed ===');
    } catch (e) {
      print('Test speech failed: $e');
    }
  }

  // Method to check TTS status and capabilities
  static Future<Map<String, dynamic>> getTTSStatus() async {
    try {
      if (!_isInitialized) {
        await initialize();
      }

      var languages = await _flutterTts.getLanguages;
      var voices = await _flutterTts.getVoices;

      return {
        'languages': languages,
        'voices': voices,
        'isInitialized': _isInitialized,
      };
    } catch (e) {
      print('Failed to get TTS status: $e');
      return {
        'error': e.toString(),
        'isInitialized': _isInitialized,
      };
    }
  }
}
