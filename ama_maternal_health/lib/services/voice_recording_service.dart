import 'package:flutter_sound/flutter_sound.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';

class VoiceRecordingService {
  static final FlutterSoundRecorder _recorder = FlutterSoundRecorder();
  static bool _isInitialized = false;
  static bool _isRecording = false;
  static String? _currentRecordingPath;

  static Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      print('Voice Recording Service: Starting initialization...');

      // Request microphone permission
      PermissionStatus status = await Permission.microphone.request();
      if (!status.isGranted) {
        print('Voice Recording Service: Microphone permission not granted');
        throw Exception('Microphone permission required');
      }

      // Initialize the recorder
      await _recorder.openRecorder();
      _isInitialized = true;
      print('Voice Recording Service: Initialization completed successfully');
    } catch (e) {
      print('Voice Recording Service: Failed to initialize: $e');
      _isInitialized = true; // Mark as initialized to prevent retries
      rethrow;
    }
  }

  static Future<bool> startRecording() async {
    try {
      print('Voice Recording Service: Starting recording process...');

      // Always reinitialize to ensure recorder is open
      _isInitialized = false;
      await initialize();

      if (_isRecording) {
        print('Already recording, stopping current recording first');
        await stopRecording();
      }

      // Get temporary directory for recording
      final directory = await getTemporaryDirectory();
      _currentRecordingPath =
          '${directory.path}/voice_recording_${DateTime.now().millisecondsSinceEpoch}.aac';

      print('Voice Recording Service: Recording path: $_currentRecordingPath');

      // Start recording
      print('Voice Recording Service: Starting recorder...');
      await _recorder.startRecorder(
        toFile: _currentRecordingPath!,
        codec: Codec.aacADTS,
      );

      _isRecording = true;
      print('Voice Recording Service: Recording started successfully');
      return true;
    } catch (e) {
      print('Voice Recording Service: Failed to start recording: $e');
      _isRecording = false;
      return false;
    }
  }

  static Future<List<int>?> stopRecording() async {
    try {
      if (!_isRecording) {
        print('Not currently recording');
        return null;
      }

      // Stop recording
      String? recordingPath = await _recorder.stopRecorder();
      _isRecording = false;

      if (recordingPath == null || recordingPath.isEmpty) {
        print('Voice Recording Service: No recording path returned');
        return null;
      }

      // Read the recorded file
      File audioFile = File(recordingPath);
      if (!await audioFile.exists()) {
        print('Voice Recording Service: Recording file not found');
        return null;
      }

      List<int> audioData = await audioFile.readAsBytes();
      print(
          'Voice Recording Service: Recording stopped, got ${audioData.length} bytes');

      // Clean up the file
      try {
        await audioFile.delete();
      } catch (e) {
        print('Voice Recording Service: Failed to delete temporary file: $e');
      }

      return audioData;
    } catch (e) {
      print('Voice Recording Service: Failed to stop recording: $e');
      _isRecording = false;
      return null;
    }
  }

  static Future<void> cancelRecording() async {
    try {
      if (_isRecording) {
        await _recorder.stopRecorder();
        _isRecording = false;
        print('Voice Recording Service: Recording cancelled');
      }
    } catch (e) {
      print('Voice Recording Service: Failed to cancel recording: $e');
    }
  }

  static bool get isRecording => _isRecording;
  static bool get isAvailable => _isInitialized;

  static Future<void> dispose() async {
    try {
      if (_isRecording) {
        await _recorder.stopRecorder();
        _isRecording = false;
      }
      await _recorder.closeRecorder();
      _isInitialized = false;
      print('Voice Recording Service: Disposed successfully');
    } catch (e) {
      print('Voice Recording Service: Failed to dispose: $e');
    }
  }

  // Test recording functionality
  static Future<bool> testRecording() async {
    try {
      print('Voice Recording Service: Testing recording functionality...');

      // Test initialization
      await initialize();

      // Test starting recording
      bool startSuccess = await startRecording();
      if (!startSuccess) {
        print('❌ Recording test failed: Could not start recording');
        return false;
      }

      // Wait a bit
      await Future.delayed(const Duration(seconds: 2));

      // Test stopping recording
      List<int>? audioData = await stopRecording();
      if (audioData == null || audioData.isEmpty) {
        print('❌ Recording test failed: No audio data received');
        return false;
      }

      print('✅ Recording test successful: Got ${audioData.length} bytes');
      return true;
    } catch (e) {
      print('❌ Recording test failed: $e');
      return false;
    }
  }

  // Simple recorder test
  static Future<bool> testRecorderOpen() async {
    try {
      print('Voice Recording Service: Testing recorder open...');
      await _recorder.openRecorder();
      print('✅ Recorder opened successfully');
      return true;
    } catch (e) {
      print('❌ Recorder open failed: $e');
      return false;
    }
  }

  // Check microphone permission status
  static Future<bool> checkMicrophonePermission() async {
    try {
      PermissionStatus status = await Permission.microphone.status;
      print('Voice Recording Service: Current permission status: $status');
      return status.isGranted;
    } catch (e) {
      print(
          'Voice Recording Service: Failed to check microphone permission: $e');
      return false;
    }
  }

  // Request microphone permission
  static Future<bool> requestMicrophonePermission() async {
    try {
      print('Voice Recording Service: Requesting microphone permission...');
      PermissionStatus status = await Permission.microphone.request();
      print('Voice Recording Service: Permission request result: $status');

      if (status.isGranted) {
        print('Voice Recording Service: Permission granted successfully');
        return true;
      } else if (status.isDenied) {
        print('Voice Recording Service: Permission denied by user');
        return false;
      } else if (status.isPermanentlyDenied) {
        print('Voice Recording Service: Permission permanently denied');
        return false;
      } else {
        print('Voice Recording Service: Permission status unknown: $status');
        return false;
      }
    } catch (e) {
      print(
          'Voice Recording Service: Failed to request microphone permission: $e');
      return false;
    }
  }
}
