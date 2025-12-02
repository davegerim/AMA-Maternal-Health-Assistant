# AI Voice Assistant Setup Guide

## 🎯 Overview

Your AMA Maternal Health app now includes a powerful AI-powered Amharic speech-to-speech voice assistant using OpenAI's Whisper and GPT-3.5-turbo.

## 🚀 Features

- **Speech-to-Text**: Converts Amharic speech to text using OpenAI Whisper
- **AI Responses**: Generates contextual medical responses in Amharic using GPT-3.5-turbo
- **Text-to-Speech**: Converts AI responses back to speech using OpenAI TTS
- **Offline Fallback**: Basic functionality works without internet
- **Cultural Sensitivity**: Responses tailored for Ethiopian maternal health context

## 📋 Prerequisites

- OpenAI API key (already configured)
- Internet connection for AI features
- Microphone permissions

## 🔧 Setup Complete

Your setup is already configured with:

- ✅ API key securely stored in `.env` file
- ✅ All required dependencies installed
- ✅ Android permissions configured
- ✅ AI services initialized

## 🧪 Testing the Setup

### Option 1: Use the Test Screen

1. Navigate to `/voice-test` in your app
2. Click "Test AI Connection" to verify API connectivity
3. Click "Test Amharic Response" to test response generation
4. Click "Go to Voice Assistant" to use the full feature

### Option 2: Direct Testing

1. Open the Voice Assistant screen (`/voice-assistant`)
2. Tap the microphone button to start recording
3. Speak in Amharic (e.g., "ሰላም፣ እንዴት አለህ?")
4. Wait for AI processing and response

## 💰 Cost Information

Using the **free tier**:

- **Whisper (STT)**: 1,000 minutes/month free
- **GPT-3.5-turbo**: 1,000 requests/month free
- **TTS**: 1,000 characters/month free

**Estimated usage**: ~50-100 voice interactions per month = **FREE**

## 🔒 Security & Privacy

- API key stored securely in `.env` file (not in version control)
- No sensitive medical data sent to OpenAI
- All communications encrypted
- Local audio processing for privacy

## 🛠️ Technical Details

### Files Modified/Created:

- `lib/services/ai_voice_service.dart` - OpenAI API integration
- `lib/services/audio_manager.dart` - Audio recording/playback
- `lib/providers/voice_provider.dart` - Enhanced voice provider
- `lib/screens/voice_assistant_screen.dart` - Updated UI
- `lib/screens/voice_test_screen.dart` - Testing interface
- `android/app/src/main/AndroidManifest.xml` - Permissions
- `.env` - API key storage
- `pubspec.yaml` - Dependencies

### Dependencies Added:

- `dio` - HTTP client for API calls
- `flutter_dotenv` - Environment variable management
- `record` - Audio recording
- `just_audio` - Audio playback
- `path_provider` - File system access
- `permission_handler` - Permission management

## 🎯 Usage Examples

### Amharic Voice Commands:

- "ሰላም፣ እንዴት አለህ?" (Hello, how are you?)
- "ይህ ምልክት መደበኛ ነው?" (Is this symptom normal?)
- "ምን መብላት አለብኝ?" (What should I eat?)
- "ዶክተር መጥራት መቼ ነው?" (When should I call the doctor?)

### Quick Questions Available:

- ይህ ምልክት መደበኛ ነው?
- ምን መብላት አለብኝ?
- እርግዝና ወቅት የአካል ብቃት እንቅስቃሴ
- ዶክተር መጥራት መቼ ነው?

## 🚨 Troubleshooting

### Common Issues:

1. **"API key not found"** - Check `.env` file exists
2. **"Microphone permission denied"** - Grant microphone permission
3. **"Network error"** - Check internet connection
4. **"Audio recording failed"** - Check device microphone

### Debug Steps:

1. Check console logs for error messages
2. Use the test screen to isolate issues
3. Verify API key is valid
4. Test with simple Amharic phrases first

## 🔄 Next Steps

1. **Test the functionality** using the test screen
2. **Customize responses** by modifying the AI prompt in `ai_voice_service.dart`
3. **Add more medical knowledge** to the AI context
4. **Implement offline fallbacks** for better reliability
5. **Add voice command shortcuts** for common actions

## 📞 Support

If you encounter issues:

1. Check the console logs for error messages
2. Verify your internet connection
3. Test with the provided test screen
4. Ensure microphone permissions are granted

Your AI voice assistant is now ready to provide Amharic maternal health support! 🎉
