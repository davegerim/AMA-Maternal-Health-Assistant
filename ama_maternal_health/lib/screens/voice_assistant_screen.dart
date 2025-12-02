import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/voice_provider.dart';
import '../services/audio_manager.dart';
import '../services/addis_assistant_service.dart';
import '../services/voice_recording_service.dart';
import '../services/huggingface_service.dart';
import '../services/web_tts_service.dart';
import '../widgets/permission_dialog.dart';
import '../utils/theme.dart';

class VoiceAssistantScreen extends StatefulWidget {
  const VoiceAssistantScreen({Key? key}) : super(key: key);

  @override
  State<VoiceAssistantScreen> createState() => _VoiceAssistantScreenState();
}

class _VoiceAssistantScreenState extends State<VoiceAssistantScreen>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  late AnimationController _waveController;
  late Animation<double> _waveAnimation;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
  }

  void _initializeAnimations() {
    _pulseController = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.2,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));

    _waveController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    _waveAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _waveController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _waveController.dispose();
    super.dispose();
  }

  void _toggleListening() {
    final voiceProvider = Provider.of<VoiceProvider>(context, listen: false);

    if (voiceProvider.isListening) {
      voiceProvider.stopVoiceInteraction();
      _pulseController.stop();
      _waveController.stop();
    } else {
      voiceProvider.startVoiceInteraction();
      _pulseController.repeat(reverse: true);
      _waveController.repeat();
    }
  }

  Future<void> _requestMicrophonePermission() async {
    final voiceProvider = Provider.of<VoiceProvider>(context, listen: false);
    try {
      bool granted = await VoiceRecordingService.requestMicrophonePermission();
      if (granted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Microphone permission granted!'),
            backgroundColor: Colors.green,
          ),
        );
        voiceProvider.setErrorMessage(''); // Clear previous error
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
                'Microphone permission denied. Please grant permission in your device settings.'),
            backgroundColor: Colors.red,
          ),
        );
        voiceProvider.setErrorMessage(
            'Microphone permission denied. Please grant permission in your device settings.');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Microphone permission failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
      voiceProvider.setErrorMessage(
          'Microphone permission failed. Please grant manually.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.softCream,
      appBar: AppBar(
        title: const Text('Voice Assistant'),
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
                    'AI Voice Assistant',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.darkViolet,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Ask me anything about your pregnancy and health',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[600],
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Voice interface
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
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Microphone button with animations
                        GestureDetector(
                          onTap: _toggleListening,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              // Sound waves
                              if (voiceProvider.isListening)
                                ...List.generate(3, (index) {
                                  return AnimatedBuilder(
                                    animation: _waveAnimation,
                                    builder: (context, child) {
                                      return Transform.scale(
                                        scale: 1.0 +
                                            (_waveAnimation.value * 0.5) +
                                            (index * 0.2),
                                        child: Container(
                                          width: 120,
                                          height: 120,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: AppTheme.deepViolet
                                                  .withOpacity(
                                                      0.3 - index * 0.1),
                                              width: 2,
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  );
                                }),

                              // Microphone button
                              AnimatedBuilder(
                                animation: _pulseAnimation,
                                builder: (context, child) {
                                  return Transform.scale(
                                    scale: voiceProvider.isListening
                                        ? _pulseAnimation.value
                                        : 1.0,
                                    child: Container(
                                      width: 120,
                                      height: 120,
                                      decoration: BoxDecoration(
                                        color: voiceProvider.isListening
                                            ? AppTheme.dangerRed
                                            : AppTheme.deepViolet,
                                        shape: BoxShape.circle,
                                        boxShadow: [
                                          BoxShadow(
                                            color: (voiceProvider.isListening
                                                    ? AppTheme.dangerRed
                                                    : AppTheme.deepViolet)
                                                .withOpacity(0.3),
                                            blurRadius: 20,
                                            spreadRadius: 5,
                                          ),
                                        ],
                                      ),
                                      child: Icon(
                                        voiceProvider.isListening
                                            ? Icons.stop
                                            : Icons.mic,
                                        size: 60,
                                        color: Colors.white,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Status text
                        Text(
                          voiceProvider.isListening
                              ? 'Listening...'
                              : 'Tap to speak',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: voiceProvider.isListening
                                ? AppTheme.dangerRed
                                : AppTheme.darkViolet,
                          ),
                        ),

                        const SizedBox(height: 12),

                        // Instructions text
                        Text(
                          'Ask me about pregnancy symptoms, nutrition, or general health',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                          textAlign: TextAlign.center,
                        ),

                        // Error message display
                        if (voiceProvider.hasError)
                          Container(
                            padding: const EdgeInsets.all(12),
                            margin: const EdgeInsets.only(top: 12),
                            decoration: BoxDecoration(
                              color: AppTheme.dangerRed.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppTheme.dangerRed.withOpacity(0.3),
                              ),
                            ),
                            child: Column(
                              children: [
                                Row(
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
                                          color: AppTheme.dangerRed,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                if (voiceProvider.errorMessage
                                    .contains('permission'))
                                  Padding(
                                    padding: const EdgeInsets.only(top: 8),
                                    child: ElevatedButton(
                                      onPressed: () =>
                                          _requestMicrophonePermission(),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppTheme.dangerRed,
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 16, vertical: 8),
                                      ),
                                      child: const Text(
                                          'Grant Microphone Permission'),
                                    ),
                                  ),
                              ],
                            ),
                          ),

                        // Processing indicator
                        if (voiceProvider.isProcessing)
                          Container(
                            padding: const EdgeInsets.all(12),
                            margin: const EdgeInsets.only(top: 12),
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
                                  'AI is processing...',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: AppTheme.darkViolet,
                                  ),
                                ),
                              ],
                            ),
                          ),

                        // Transcription display
                        if (voiceProvider.lastTranscription.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.all(12),
                            margin: const EdgeInsets.only(top: 12),
                            decoration: BoxDecoration(
                              color: AppTheme.deepViolet.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              voiceProvider.lastTranscription,
                              style: const TextStyle(
                                fontSize: 14,
                                color: AppTheme.darkViolet,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),

                        // AI Response display
                        if (voiceProvider.lastAIResponse.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.all(12),
                            margin: const EdgeInsets.only(top: 12),
                            decoration: BoxDecoration(
                              color: AppTheme.successGreen.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              voiceProvider.lastAIResponse,
                              style: const TextStyle(
                                fontSize: 14,
                                color: AppTheme.darkViolet,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Quick questions in English
                  const Text(
                    'Quick Questions',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.darkViolet,
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Quick questions in a vertical layout
                  Column(
                    children: [
                      _buildQuickQuestion('Is this symptom normal?'),
                      const SizedBox(height: 8),
                      _buildQuickQuestion('What should I eat?'),
                      const SizedBox(height: 8),
                      _buildQuickQuestion('Exercise during pregnancy'),
                      const SizedBox(height: 8),
                      _buildQuickQuestion('When to call doctor?'),
                    ],
                  ),

                  // Add some bottom padding to prevent overflow
                  const SizedBox(height: 20),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildQuickQuestion(String question) {
    return GestureDetector(
      onTap: () async {
        final voiceProvider =
            Provider.of<VoiceProvider>(context, listen: false);

        try {
          // Set processing state
          voiceProvider.setProcessing(true);
          voiceProvider.setErrorMessage('');

          // Update transcription to show the question
          voiceProvider.updateTranscription(question);

          // Generate AI response using Addis Assistant API
          String aiResponse =
              await _generateResponseWithAddisAssistant(question);

          // Add to conversation
          voiceProvider.addToConversation(question, aiResponse);

          // Update AI response in UI
          voiceProvider.updateAIResponse(aiResponse);

          // Speak the response
          try {
            // Check if the response is in English and handle it appropriately
            if (_isEnglishText(aiResponse)) {
              print('Response is in English, using simple TTS');
              await AudioManager.speak(aiResponse);
            } else {
              print('Response contains Amharic text, using Amharic TTS');
              // For Amharic text, try to speak it directly
              await AudioManager.speak(aiResponse);
            }
          } catch (speakError) {
            print('Speech failed: $speakError');
            voiceProvider.setErrorMessage(
                'Speech synthesis failed. Response displayed above.');
          }
        } catch (e) {
          print('Quick question error: $e');

          // Show context-aware fallback response
          String fallbackResponse = _getFallbackResponse(question);
          voiceProvider.updateAIResponse(fallbackResponse);
          voiceProvider
              .setErrorMessage('Using fallback response due to API error.');

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                  'Using fallback response. Check the test button to verify API connection.'),
              backgroundColor: Colors.orange,
            ),
          );
        } finally {
          // Clear processing state
          voiceProvider.setProcessing(false);
        }
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: AppTheme.deepViolet.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.deepViolet.withOpacity(0.3)),
        ),
        child: Text(
          question,
          style: const TextStyle(
            fontSize: 16,
            color: AppTheme.darkViolet,
            fontWeight: FontWeight.w500,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  // Generate response using Addis Assistant API
  Future<String> _generateResponseWithAddisAssistant(String question) async {
    try {
      print('Generating response with Addis Assistant for: $question');

      // Use Addis Assistant service to generate maternal health response
      String response =
          await AddisAssistantService.generateMaternalHealthResponse(question);

      // Clean up the response
      response = response.trim();
      if (response.isEmpty) {
        throw Exception('Empty response from Addis Assistant');
      }

      print('Addis Assistant response: $response');
      return response;
    } catch (e) {
      print('Addis Assistant generation failed: $e');

      // Show user-friendly error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              'Using local response due to API issue: ${e.toString().substring(0, 50)}...'),
          backgroundColor: Colors.orange,
          duration: const Duration(seconds: 3),
        ),
      );

      // Fallback to local responses
      return _getFallbackResponse(question);
    }
  }

  // Check if text is in English
  bool _isEnglishText(String text) {
    // Simple check for English characters vs Amharic
    RegExp amharicRegex = RegExp(r'[\u1200-\u137F]');
    return !amharicRegex.hasMatch(text);
  }

  // Get fallback response for when API fails
  String _getFallbackResponse(String question) {
    // Simple fallback responses based on the question
    if (question.toLowerCase().contains('symptom')) {
      return 'If you\'re experiencing unusual symptoms during pregnancy, it\'s always best to consult with your healthcare provider. Common symptoms like morning sickness, fatigue, and mild cramping are usually normal, but any severe or persistent symptoms should be evaluated by a doctor.';
    } else if (question.toLowerCase().contains('eat')) {
      return 'During pregnancy, focus on a balanced diet with plenty of fruits, vegetables, whole grains, lean proteins, and dairy products. Avoid raw fish, unpasteurized dairy, and excessive caffeine. Stay hydrated and consider taking prenatal vitamins as recommended by your doctor.';
    } else if (question.toLowerCase().contains('exercise')) {
      return 'Exercise during pregnancy is generally safe and beneficial. Low-impact activities like walking, swimming, and prenatal yoga are excellent choices. Avoid high-impact sports and activities with risk of falling. Always consult your doctor before starting or continuing an exercise routine.';
    } else if (question.toLowerCase().contains('doctor')) {
      return 'Call your doctor immediately if you experience severe abdominal pain, heavy bleeding, severe headaches, vision changes, or decreased fetal movement. For routine concerns, contact your healthcare provider during office hours.';
    } else {
      return 'I\'m here to help with your pregnancy and health questions. For specific medical advice, please consult with your healthcare provider. You can ask me about common pregnancy symptoms, nutrition, exercise, and when to seek medical attention.';
    }
  }
}
