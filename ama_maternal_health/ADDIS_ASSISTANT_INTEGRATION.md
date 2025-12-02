# Addis Assistant API Integration

This document describes the integration of the Addis Assistant API into the AMA Maternal Health app for voice assistance functionality.

## Overview

The Addis Assistant API provides:

- **Text Generation (Chat)**: AI-powered responses in Amharic
- **Text-to-Speech (TTS)**: Convert Amharic text to natural speech
- **Speech-to-Text (STT)**: Convert Amharic speech to text

## API Configuration

### API Key

The API key is configured in `lib/services/api_config.dart`:

```dart
static const String apiKey = 'sk_830ab5fb-6c79-4276-83d8-7a653ad97670_dc8b5a35c6b01dcd16db4bb725913c8f507eec98f4af6aeaf8f19ad1e8e83295';
```

### Base URL

```dart
static const String baseUrl = 'https://api.addisassistant.com/api/v1';
```

## Services

### 1. AddisAssistantService (`lib/services/addis_assistant_service.dart`)

Main service for interacting with the Addis Assistant API.

#### Key Methods:

- `generateText(String prompt, {String language = 'am'})`: Generate text responses
- `generateSpeech(String text, {String language = 'am'})`: Convert text to speech
- `transcribeAudio(List<int> audioData, {String language = 'am'})`: Convert speech to text
- `speechToSpeech(List<int> audioData, {String language = 'am'})`: Complete pipeline
- `generateMaternalHealthResponse(String userInput, {String language = 'am'})`: Specialized for maternal health
- `testConnection()`: Test API connectivity
- `testTTS()`: Test text-to-speech functionality

#### Example Usage:

```dart
// Generate maternal health response
String response = await AddisAssistantService.generateMaternalHealthResponse(
  'What should I eat during pregnancy?',
  language: 'am'
);

// Convert text to speech
List<int> audioData = await AddisAssistantService.generateSpeech(
  'ሰላም፣ ይህ የፈተና መልእክት ነው።',
  language: 'am'
);
```

### 2. VoiceRecordingService (`lib/services/voice_recording_service.dart`)

Handles audio recording for speech input.

#### Key Methods:

- `startRecording()`: Start audio recording
- `stopRecording()`: Stop recording and return audio data
- `testRecording()`: Test recording functionality

### 3. AudioManager (`lib/services/audio_manager.dart`)

Manages audio playback and integrates with Addis Assistant TTS.

#### Key Methods:

- `playAddisAssistantAudio(List<int> audioData)`: Play Addis Assistant generated audio
- `speak(String text)`: Text-to-speech with fallback options

## Voice Provider Integration

The `VoiceProvider` (`lib/providers/voice_provider.dart`) orchestrates the complete voice interaction:

1. **Start Recording**: User taps microphone button
2. **Stop Recording**: User taps stop button
3. **Process Audio**:
   - Transcribe audio to text using Addis Assistant
   - Generate AI response for maternal health
   - Convert response to speech
   - Play audio response

## UI Components

### 1. VoiceAssistantScreen (`lib/screens/voice_assistant_screen.dart`)

Main voice assistant interface with:

- Microphone button with animations
- Real-time status display
- Quick question buttons
- Conversation history
- Error handling

### 2. AddisAssistantTestScreen (`lib/screens/addis_assistant_test_screen.dart`)

Comprehensive testing interface for:

- API connection testing
- Text generation testing
- Text-to-speech testing
- Complete pipeline testing
- Detailed test results

## API Endpoints

### Text Generation

```
POST /chat_generate
Headers: X-API-Key: YOUR_API_KEY
Body: {
  "prompt": "user input",
  "target_language": "am"
}
Response: {
  "response_text": "AI response"
}
```

### Text-to-Speech

```
POST /audio
Headers: X-API-Key: YOUR_API_KEY
Body: {
  "text": "text to convert",
  "language": "am"
}
Response: {
  "audio": "base64_encoded_audio_data"
}
```

### Speech-to-Text

```
POST /chat_generate
Headers: X-API-Key: YOUR_API_KEY
Content-Type: multipart/form-data
Body: {
  "chat_audio_input": audio_file,
  "request_data": "{\"target_language\": \"am\"}"
}
Response: {
  "response_text": "transcribed_text"
}
```

## Error Handling

The integration includes comprehensive error handling:

1. **API Connection Errors**: Network issues, invalid API key
2. **Audio Recording Errors**: Permission denied, device not supported
3. **Processing Errors**: Empty responses, invalid audio format
4. **Fallback Mechanisms**: Local responses when API is unavailable

## Testing

### Manual Testing

1. Navigate to Voice Assistant screen
2. Tap the test button (bug icon) to test API connection
3. Use the comprehensive test screen (science icon) for detailed testing
4. Try quick questions to test text generation
5. Test voice recording and speech-to-speech pipeline

### Automated Testing

The `AddisAssistantTestScreen` provides automated testing for:

- API connectivity
- Text generation
- Text-to-speech
- Complete pipeline

## Dependencies

Required packages in `pubspec.yaml`:

```yaml
dependencies:
  dio: ^5.3.2
  record: ^5.0.4
  just_audio: ^0.9.36
  path_provider: ^2.1.1
  permission_handler: ^11.0.1
```

## Setup Instructions

1. **Install Dependencies**:

   ```bash
   flutter pub get
   ```

2. **Configure API Key**:
   Update the API key in `lib/services/api_config.dart`

3. **Initialize Services**:
   Services are automatically initialized in `main.dart`

4. **Test Integration**:
   - Run the app
   - Navigate to Voice Assistant
   - Use test buttons to verify functionality

## Troubleshooting

### Common Issues

1. **API Connection Failed**:

   - Check internet connection
   - Verify API key is correct
   - Check API service status

2. **Recording Not Working**:

   - Grant microphone permissions
   - Check device compatibility
   - Restart the app

3. **Speech Synthesis Failed**:
   - Check audio output settings
   - Verify TTS endpoint is working
   - Check audio format compatibility

### Debug Information

Enable debug logging by checking console output for:

- API request/response details
- Audio processing status
- Error messages and stack traces

## Future Enhancements

1. **Conversation Memory**: Maintain context across interactions
2. **Offline Mode**: Cache responses for offline use
3. **Voice Recognition**: Improve speech-to-text accuracy
4. **Multi-language Support**: Support for additional Ethiopian languages
5. **Custom Voice Models**: Personalized voice responses

## Security Considerations

1. **API Key Protection**: Store API key securely
2. **Audio Privacy**: Process audio locally when possible
3. **Data Encryption**: Encrypt sensitive health data
4. **User Consent**: Obtain explicit consent for voice recording

## Performance Optimization

1. **Audio Compression**: Optimize audio file sizes
2. **Caching**: Cache frequently used responses
3. **Background Processing**: Process audio in background threads
4. **Memory Management**: Properly dispose of audio resources
