import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/voice_provider.dart';
import '../services/voice_recording_service.dart';
import '../services/addis_assistant_service.dart';
import '../services/audio_manager.dart';
import '../utils/theme.dart';

class VoiceTestScreen extends StatefulWidget {
  const VoiceTestScreen({Key? key}) : super(key: key);

  @override
  State<VoiceTestScreen> createState() => _VoiceTestScreenState();
}

class _VoiceTestScreenState extends State<VoiceTestScreen> {
  Map<String, bool> _testResults = {};
  bool _isRunningTests = false;

  @override
  void initState() {
    super.initState();
    _initializeTestResults();
  }

  void _initializeTestResults() {
    _testResults = {
      'microphone_permission': false,
      'voice_recording': false,
      'addis_assistant_api': false,
      'text_generation': false,
      'speech_synthesis': false,
      'amharic_speech': false,
    };
  }

  Future<void> _runAllTests() async {
    setState(() {
      _isRunningTests = true;
    });

    try {
      // Test 1: Microphone Permission
      await _testMicrophonePermission();

      // Test 2: Voice Recording
      await _testVoiceRecording();

      // Test 3: Addis Assistant API Connection
      await _testAddisAssistantAPI();

      // Test 4: Text Generation
      await _testTextGeneration();

      // Test 5: Speech Synthesis
      await _testSpeechSynthesis();

      // Test 6: Amharic Speech
      await _testAmharicSpeech();

      _showTestSummary();
    } catch (e) {
      print('Test suite failed: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Test suite failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isRunningTests = false;
      });
    }
  }

  Future<void> _testMicrophonePermission() async {
    try {
      print('Testing microphone permission...');
      bool hasPermission = await VoiceRecordingService.testRecording();

      setState(() {
        _testResults['microphone_permission'] = hasPermission;
      });

      if (hasPermission) {
        print('✅ Microphone permission test passed');
      } else {
        print('❌ Microphone permission test failed');
      }
    } catch (e) {
      print('❌ Microphone permission test error: $e');
      setState(() {
        _testResults['microphone_permission'] = false;
      });
    }
  }

  Future<void> _testVoiceRecording() async {
    try {
      print('Testing voice recording...');
      bool recordingSuccess = await VoiceRecordingService.testRecording();

      setState(() {
        _testResults['voice_recording'] = recordingSuccess;
      });

      if (recordingSuccess) {
        print('✅ Voice recording test passed');
      } else {
        print('❌ Voice recording test failed');
      }
    } catch (e) {
      print('❌ Voice recording test error: $e');
      setState(() {
        _testResults['voice_recording'] = false;
      });
    }
  }

  Future<void> _testAddisAssistantAPI() async {
    try {
      print('Testing Addis Assistant API connection...');
      bool apiSuccess = await AddisAssistantService.testConnection();

      setState(() {
        _testResults['addis_assistant_api'] = apiSuccess;
      });

      if (apiSuccess) {
        print('✅ Addis Assistant API test passed');
      } else {
        print('❌ Addis Assistant API test failed');
      }
    } catch (e) {
      print('❌ Addis Assistant API test error: $e');
      setState(() {
        _testResults['addis_assistant_api'] = false;
      });
    }
  }

  Future<void> _testTextGeneration() async {
    try {
      print('Testing text generation...');
      String response =
          await AddisAssistantService.generateMaternalHealthResponse(
              'Is this symptom normal?');

      bool success = response.isNotEmpty;
      setState(() {
        _testResults['text_generation'] = success;
      });

      if (success) {
        print('✅ Text generation test passed');
      } else {
        print('❌ Text generation test failed');
      }
    } catch (e) {
      print('❌ Text generation test error: $e');
      setState(() {
        _testResults['text_generation'] = false;
      });
    }
  }

  Future<void> _testSpeechSynthesis() async {
    try {
      print('Testing speech synthesis...');
      await AudioManager.speak('Hello, this is a test of speech synthesis.');

      setState(() {
        _testResults['speech_synthesis'] = true;
      });

      print('✅ Speech synthesis test passed');
    } catch (e) {
      print('❌ Speech synthesis test error: $e');
      setState(() {
        _testResults['speech_synthesis'] = false;
      });
    }
  }

  Future<void> _testAmharicSpeech() async {
    try {
      print('Testing Amharic speech...');
      await AudioManager.speak('ሰላም፣ ይህ የፈተና መልእክት ነው።');

      setState(() {
        _testResults['amharic_speech'] = true;
      });

      print('✅ Amharic speech test passed');
    } catch (e) {
      print('❌ Amharic speech test error: $e');
      setState(() {
        _testResults['amharic_speech'] = false;
      });
    }
  }

  void _showTestSummary() {
    int passedTests = _testResults.values.where((result) => result).length;
    int totalTests = _testResults.length;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Test Results: $passedTests/$totalTests Passed'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: _testResults.entries.map((entry) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Icon(
                      entry.value ? Icons.check_circle : Icons.error,
                      color: entry.value ? Colors.green : Colors.red,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _getTestName(entry.key),
                        style: TextStyle(
                          color: entry.value ? Colors.green : Colors.red,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  String _getTestName(String key) {
    switch (key) {
      case 'microphone_permission':
        return 'Microphone Permission';
      case 'voice_recording':
        return 'Voice Recording';
      case 'addis_assistant_api':
        return 'Addis Assistant API';
      case 'text_generation':
        return 'Text Generation';
      case 'speech_synthesis':
        return 'Speech Synthesis';
      case 'amharic_speech':
        return 'Amharic Speech';
      default:
        return key;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.softCream,
      appBar: AppBar(
        title: const Text('Voice Assistant Test'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Voice Assistant Test Suite',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.darkViolet,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Run comprehensive tests to verify all voice assistant components',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 30),

              // Test Results Display
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Test Results',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.darkViolet,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ..._testResults.entries.map((entry) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            Icon(
                              entry.value ? Icons.check_circle : Icons.error,
                              color: entry.value ? Colors.green : Colors.red,
                              size: 20,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _getTestName(entry.key),
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: AppTheme.darkViolet,
                                ),
                              ),
                            ),
                            Text(
                              entry.value ? 'PASS' : 'FAIL',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: entry.value ? Colors.green : Colors.red,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Action Buttons
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isRunningTests ? null : _runAllTests,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.deepViolet,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isRunningTests
                      ? const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor:
                                    AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            ),
                            SizedBox(width: 12),
                            Text(
                              'Running Tests...',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        )
                      : const Text(
                          'Run All Tests',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),

              const SizedBox(height: 16),

              // Individual Test Buttons
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed:
                          _isRunningTests ? null : _testMicrophonePermission,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.warmGold,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'Test Microphone',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed:
                          _isRunningTests ? null : _testAddisAssistantAPI,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.successGreen,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'Test API',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isRunningTests ? null : _testSpeechSynthesis,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.dangerRed,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'Test Speech',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isRunningTests ? null : _testAmharicSpeech,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.deepViolet,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'Test Amharic',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Instructions
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.deepViolet.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border:
                      Border.all(color: AppTheme.deepViolet.withOpacity(0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Test Instructions',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.darkViolet,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '• Run all tests to check complete functionality\n'
                      '• Individual tests help isolate specific issues\n'
                      '• Check console logs for detailed error information\n'
                      '• Ensure microphone permissions are granted',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
