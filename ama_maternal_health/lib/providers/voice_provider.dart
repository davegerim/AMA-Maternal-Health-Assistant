import 'package:flutter/foundation.dart';
import '../services/voice_recording_service.dart';
import '../services/addis_assistant_service.dart';
import '../services/audio_manager.dart';

class VoiceProvider with ChangeNotifier {
  bool _isListening = false;
  bool _isProcessing = false;
  String _lastTranscription = '';
  String _lastAIResponse = '';
  List<Map<String, String>> _conversationHistory = [];
  String _errorMessage = '';

  bool get isListening => _isListening;
  bool get isProcessing => _isProcessing;
  String get lastTranscription => _lastTranscription;
  String get lastAIResponse => _lastAIResponse;
  List<Map<String, String>> get conversationHistory => _conversationHistory;
  String get errorMessage => _errorMessage;

  void startListening() {
    _isListening = true;
    _errorMessage = '';
    notifyListeners();
  }

  void stopListening() {
    _isListening = false;
    notifyListeners();
  }

  void startVoiceInteraction() async {
    try {
      _isListening = true;
      _errorMessage = '';
      notifyListeners();

      // Check microphone permission first
      bool hasPermission =
          await VoiceRecordingService.checkMicrophonePermission();
      if (!hasPermission) {
        // Try to request permission
        hasPermission =
            await VoiceRecordingService.requestMicrophonePermission();
        if (!hasPermission) {
          _errorMessage =
              'Microphone permission required. Please grant permission in your device settings and try again.';
          _isListening = false;
          notifyListeners();
          return;
        }
      }

      // Start recording
      bool recordingStarted = await VoiceRecordingService.startRecording();
      if (!recordingStarted) {
        _errorMessage =
            'Failed to start recording. Please check microphone permissions and try again.';
        _isListening = false;
        notifyListeners();
        return;
      }

      print('Voice interaction started successfully');
    } catch (e) {
      _errorMessage = 'Failed to start voice interaction: $e';
      _isListening = false;
      notifyListeners();
    }
  }

  void stopVoiceInteraction() async {
    try {
      _isListening = false;
      notifyListeners();

      // Stop recording and process audio
      List<int>? audioData = await VoiceRecordingService.stopRecording();
      if (audioData != null && audioData.isNotEmpty) {
        await _processVoiceInput(audioData);
      } else {
        _errorMessage = 'No audio recorded. Please try again.';
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = 'Failed to stop voice interaction: $e';
      notifyListeners();
    }
  }

  Future<void> _processVoiceInput(List<int> audioData) async {
    try {
      setProcessing(true);
      setErrorMessage('');

      // Step 1: Transcribe audio to text
      String transcription =
          await AddisAssistantService.transcribeAudio(audioData);
      updateTranscription(transcription);

      if (transcription.isEmpty) {
        setErrorMessage(
            'Could not understand the audio. Please try speaking clearly.');
        setProcessing(false);
        return;
      }

      // Step 2: Generate AI response
      String aiResponse =
          await AddisAssistantService.generateMaternalHealthResponse(
              transcription);
      updateAIResponse(aiResponse);

      // Step 3: Add to conversation
      addToConversation(transcription, aiResponse);

      // Step 4: Convert response to speech
      try {
        List<int> responseAudio =
            await AddisAssistantService.generateSpeech(aiResponse);
        await AudioManager.playAddisAssistantAudio(responseAudio);
      } catch (speakError) {
        print('Speech synthesis failed: $speakError');
        // Try to speak the text directly as fallback
        try {
          await AudioManager.speak(aiResponse);
        } catch (fallbackError) {
          print('Fallback speech also failed: $fallbackError');
          // Continue without speech - text response is still available
        }
      }

      setProcessing(false);
    } catch (e) {
      setErrorMessage('Failed to process voice input: $e');
      setProcessing(false);
    }
  }

  void setProcessing(bool processing) {
    _isProcessing = processing;
    if (!processing) {
      _errorMessage = '';
    }
    notifyListeners();
  }

  void updateTranscription(String transcription) {
    _lastTranscription = transcription;
    notifyListeners();
  }

  void updateAIResponse(String response) {
    _lastAIResponse = response;
    notifyListeners();
  }

  void setErrorMessage(String error) {
    _errorMessage = error;
    notifyListeners();
  }

  void addToConversation(String user, String assistant) {
    _conversationHistory.add({
      'user': user,
      'assistant': assistant,
      'timestamp': DateTime.now().toIso8601String(),
    });
    notifyListeners();
  }

  void clearConversation() {
    _conversationHistory.clear();
    _lastTranscription = '';
    _lastAIResponse = '';
    _errorMessage = '';
    notifyListeners();
  }

  void clearError() {
    _errorMessage = '';
    notifyListeners();
  }

  // Get conversation summary
  String getConversationSummary() {
    if (_conversationHistory.isEmpty) {
      return 'No conversation history';
    }

    return '${_conversationHistory.length} interactions recorded';
  }

  // Check if there's an active error
  bool get hasError => _errorMessage.isNotEmpty;

  // Get the last conversation entry
  Map<String, String>? get lastConversationEntry {
    if (_conversationHistory.isEmpty) return null;
    return _conversationHistory.last;
  }

  // Test voice recording functionality
  Future<bool> testVoiceRecording() async {
    try {
      setProcessing(true);
      setErrorMessage('');

      bool testResult = await VoiceRecordingService.testRecording();

      if (testResult) {
        setErrorMessage('');
      } else {
        setErrorMessage(
            'Voice recording test failed. Please check microphone permissions.');
      }

      setProcessing(false);
      return testResult;
    } catch (e) {
      setErrorMessage('Voice recording test error: $e');
      setProcessing(false);
      return false;
    }
  }
}
