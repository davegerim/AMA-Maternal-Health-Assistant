import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/voice_provider.dart';
import '../services/addis_assistant_service.dart';
import '../services/audio_manager.dart';
import '../utils/theme.dart';

class AddisAssistantTestScreen extends StatefulWidget {
  const AddisAssistantTestScreen({Key? key}) : super(key: key);

  @override
  State<AddisAssistantTestScreen> createState() =>
      _AddisAssistantTestScreenState();
}

class _AddisAssistantTestScreenState extends State<AddisAssistantTestScreen> {
  String _testResults = '';
  bool _isTesting = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.softCream,
      appBar: AppBar(
        title: const Text('Addis Assistant API Test'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Consumer<VoiceProvider>(
        builder: (context, voiceProvider, child) {
          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  const Text(
                    'Addis Assistant API Tests',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.darkViolet,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Test all Addis Assistant API functionality',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[600],
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Test buttons
                  _buildTestButton(
                    'Test API Connection',
                    Icons.wifi,
                    _testApiConnection,
                    'Test basic connectivity to Addis Assistant API',
                  ),

                  const SizedBox(height: 12),

                  _buildTestButton(
                    'Test Text Generation',
                    Icons.chat,
                    _testTextGeneration,
                    'Test text generation with maternal health context',
                  ),

                  const SizedBox(height: 12),

                  _buildTestButton(
                    'Test Text-to-Speech',
                    Icons.volume_up,
                    _testTextToSpeech,
                    'Test Amharic text-to-speech functionality',
                  ),

                  const SizedBox(height: 12),

                  _buildTestButton(
                    'Test Complete Pipeline',
                    Icons.play_circle,
                    _testCompletePipeline,
                    'Test full speech-to-speech pipeline',
                  ),

                  const SizedBox(height: 12),

                  _buildTestButton(
                    'Run All Tests',
                    Icons.playlist_play,
                    _runAllTests,
                    'Run all tests in sequence',
                  ),

                  const SizedBox(height: 30),

                  // Test results
                  if (_testResults.isNotEmpty) ...[
                    const Text(
                      'Test Results',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.darkViolet,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: AppTheme.deepViolet.withOpacity(0.3)),
                      ),
                      child: Text(
                        _testResults,
                        style: const TextStyle(
                          fontSize: 14,
                          fontFamily: 'monospace',
                          color: AppTheme.darkViolet,
                        ),
                      ),
                    ),
                  ],

                  // Processing indicator
                  if (_isTesting)
                    Container(
                      padding: const EdgeInsets.all(16),
                      margin: const EdgeInsets.only(top: 20),
                      decoration: BoxDecoration(
                        color: AppTheme.warmGold.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Text(
                            'Running tests...',
                            style: TextStyle(
                              fontSize: 16,
                              color: AppTheme.darkViolet,
                            ),
                          ),
                        ],
                      ),
                    ),

                  // Error message display
                  if (voiceProvider.hasError)
                    Container(
                      padding: const EdgeInsets.all(12),
                      margin: const EdgeInsets.only(top: 20),
                      decoration: BoxDecoration(
                        color: AppTheme.dangerRed.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppTheme.dangerRed.withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.error_outline,
                            color: AppTheme.dangerRed,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              voiceProvider.errorMessage,
                              style: TextStyle(
                                fontSize: 14,
                                color: AppTheme.dangerRed,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTestButton(
      String title, IconData icon, VoidCallback onPressed, String description) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _isTesting ? null : onPressed,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.deepViolet.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    icon,
                    color: AppTheme.deepViolet,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.darkViolet,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        description,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  color: Colors.grey[400],
                  size: 16,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _testApiConnection() async {
    setState(() {
      _isTesting = true;
      _testResults = 'Testing API connection...\n';
    });

    try {
      bool success = await AddisAssistantService.testConnection();

      setState(() {
        _testResults += success
            ? '✅ API Connection: SUCCESS\n'
            : '❌ API Connection: FAILED\n';
      });

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ API connection successful!'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('❌ API connection failed'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _testResults += '❌ API Connection: ERROR - $e\n';
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Test failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isTesting = false;
      });
    }
  }

  Future<void> _testTextGeneration() async {
    setState(() {
      _isTesting = true;
      _testResults += 'Testing text generation...\n';
    });

    try {
      String response =
          await AddisAssistantService.generateMaternalHealthResponse(
              'What should I eat during pregnancy?',
              language: 'am');

      setState(() {
        _testResults += '✅ Text Generation: SUCCESS\n';
        _testResults += 'Response: $response\n';
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Text generation successful!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      setState(() {
        _testResults += '❌ Text Generation: ERROR - $e\n';
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Text generation failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isTesting = false;
      });
    }
  }

  Future<void> _testTextToSpeech() async {
    setState(() {
      _isTesting = true;
      _testResults += 'Testing text-to-speech...\n';
    });

    try {
      List<int> audioData = await AddisAssistantService.generateSpeech(
          'ሰላም፣ ይህ የፈተና መልእክት ነው። እርግዝና ወቅት ጤናማ ምግብ መመገብ አለብዎ።',
          language: 'am');

      setState(() {
        _testResults +=
            '✅ Text-to-Speech: SUCCESS (${audioData.length} bytes)\n';
      });

      // Try to play the audio
      try {
        await AudioManager.playAddisAssistantAudio(audioData);
        setState(() {
          _testResults += '✅ Audio playback: SUCCESS\n';
        });
      } catch (playError) {
        setState(() {
          _testResults += '⚠️ Audio playback: FAILED - $playError\n';
        });
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Text-to-speech successful!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      setState(() {
        _testResults += '❌ Text-to-Speech: ERROR - $e\n';
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Text-to-speech failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isTesting = false;
      });
    }
  }

  Future<void> _testCompletePipeline() async {
    setState(() {
      _isTesting = true;
      _testResults += 'Testing complete pipeline...\n';
    });

    try {
      // Create a simple test audio (this would normally come from microphone)
      // For testing, we'll simulate with a text input
      String testInput = 'What should I eat during pregnancy?';

      // Step 1: Generate response
      String response =
          await AddisAssistantService.generateMaternalHealthResponse(testInput,
              language: 'am');

      setState(() {
        _testResults += '✅ Step 1 (Text Generation): SUCCESS\n';
      });

      // Step 2: Convert to speech
      List<int> audioData =
          await AddisAssistantService.generateSpeech(response, language: 'am');

      setState(() {
        _testResults +=
            '✅ Step 2 (Text-to-Speech): SUCCESS (${audioData.length} bytes)\n';
      });

      // Step 3: Play audio
      try {
        await AudioManager.playAddisAssistantAudio(audioData);
        setState(() {
          _testResults += '✅ Step 3 (Audio Playback): SUCCESS\n';
          _testResults += '✅ Complete Pipeline: SUCCESS\n';
        });
      } catch (playError) {
        setState(() {
          _testResults += '⚠️ Step 3 (Audio Playback): FAILED - $playError\n';
          _testResults += '⚠️ Complete Pipeline: PARTIAL SUCCESS\n';
        });
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Complete pipeline test successful!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      setState(() {
        _testResults += '❌ Complete Pipeline: ERROR - $e\n';
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Complete pipeline failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isTesting = false;
      });
    }
  }

  Future<void> _runAllTests() async {
    setState(() {
      _isTesting = true;
      _testResults = 'Running all tests...\n\n';
    });

    try {
      // Test 1: API Connection
      setState(() {
        _testResults += '=== Test 1: API Connection ===\n';
      });
      await _testApiConnection();
      await Future.delayed(const Duration(seconds: 1));

      // Test 2: Text Generation
      setState(() {
        _testResults += '\n=== Test 2: Text Generation ===\n';
      });
      await _testTextGeneration();
      await Future.delayed(const Duration(seconds: 1));

      // Test 3: Text-to-Speech
      setState(() {
        _testResults += '\n=== Test 3: Text-to-Speech ===\n';
      });
      await _testTextToSpeech();
      await Future.delayed(const Duration(seconds: 1));

      // Test 4: Complete Pipeline
      setState(() {
        _testResults += '\n=== Test 4: Complete Pipeline ===\n';
      });
      await _testCompletePipeline();

      setState(() {
        _testResults += '\n=== All Tests Completed ===\n';
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ All tests completed!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      setState(() {
        _testResults += '\n❌ Test suite failed: $e\n';
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Test suite failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isTesting = false;
      });
    }
  }
}
