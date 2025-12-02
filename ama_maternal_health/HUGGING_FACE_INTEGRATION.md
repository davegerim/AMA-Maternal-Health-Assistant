# Hugging Face AI Voice Assistant Integration

## Overview

Your AMA Maternal Health app now includes a powerful Hugging Face integration using state-of-the-art AI models for speech-to-text and text-to-speech functionality. This integration provides high-quality Amharic language support for your voice assistant.

## Features

### 🤖 AI Models Used

1. **Whisper Base** - `openai/whisper-base`

   - Audio-to-Text (Speech Recognition)
   - Supports multiple languages including Amharic
   - High accuracy speech transcription

2. **GPT-2** - `gpt2`

   - Text Generation (AI Responses)
   - Reliable text generation
   - Publicly available model

3. **FastSpeech2** - `facebook/fastspeech2-en-ljspeech`
   - Text-to-Speech (Voice Synthesis)
   - Fast and efficient speech synthesis
   - Publicly available

### 🎯 Key Capabilities

- **Speech-to-Text**: Convert spoken Amharic to text
- **AI Text Generation**: Generate contextual responses about maternal health
- **Text-to-Speech**: Convert AI responses back to natural speech
- **Complete Pipeline**: Speech → Text → AI Response → Speech

## How It Works

### 1. Speech Recognition

When you speak to the voice assistant:

- Your audio is sent to Voxtral Mini model
- The model transcribes Amharic speech to text
- Language detection automatically identifies Amharic

### 2. AI Response Generation

The transcribed text is processed:

- Voxtral Mini generates contextual responses
- Responses are tailored for maternal health topics
- Output is in Amharic language

### 3. Speech Synthesis

AI responses are converted to speech:

- Kokoro model synthesizes natural-sounding speech
- Output is in Amharic with proper pronunciation
- Audio is played through your device speakers

## Testing the Integration

### Test Button

Use the **"Test Hugging Face"** button in the Voice Assistant screen to:

- Verify API connection
- Test text generation
- Test speech synthesis
- Check overall functionality

### What the Test Does

1. **API Connection Test**: Verifies your Hugging Face token is valid
2. **Text Generation Test**: Tests AI response generation with sample text
3. **Speech Synthesis Test**: Tests text-to-speech functionality
4. **Complete Pipeline Test**: Tests the full speech-to-speech workflow

## Fallback System

The app includes a robust fallback system:

1. **Primary**: Hugging Face TTS
2. **Secondary**: Google Cloud TTS
3. **Tertiary**: Device TTS with Amharic
4. **Quaternary**: Device TTS with alternative language codes
5. **Final**: English TTS with Amharic-to-English conversion

## API Token Configuration

Your Hugging Face API token should be configured securely:

### Setup Instructions

1. Create a `.env` file in the `ama_maternal_health` directory
2. Add your Hugging Face token:
   ```
   HUGGINGFACE_API_TOKEN=your_token_here
   ```
3. Never commit the `.env` file to version control
4. Use `.env.example` as a template

### Token Management

- Store tokens in environment variables or secure storage
- Never hardcode API keys in source code
- No credit card required for basic usage
- Free tier includes generous limits
- Monitor usage in your Hugging Face account

## Usage Limits

### Free Tier Limits

- **API Calls**: 30,000 requests per month
- **Model Loading**: Automatic (may take a few seconds on first use)
- **Response Time**: 2-5 seconds for typical requests

### Best Practices

- Test the integration before heavy usage
- Monitor your API usage in Hugging Face dashboard
- Use the test button to verify functionality
- Keep the app updated for optimal performance

## Troubleshooting

### Common Issues

1. **"Hugging Face test failed"**

   - Check internet connection
   - Verify API token is valid
   - Check Hugging Face service status

2. **"No transcription generated"**

   - Speak clearly and slowly
   - Ensure microphone permissions
   - Try speaking in Amharic

3. **"Speech synthesis failed"**
   - Check audio output settings
   - Verify device volume
   - Try the fallback methods

### Error Messages

- **401 Unauthorized**: Invalid API token
- **404 Not Found**: Model temporarily unavailable
- **429 Too Many Requests**: Rate limit exceeded
- **500 Internal Server Error**: Hugging Face service issue

### Debug Information

Check the console logs for detailed error information:

- API request details
- Response data
- Error stack traces
- Performance metrics

## Performance Optimization

### Response Times

- **First Request**: 5-10 seconds (model loading)
- **Subsequent Requests**: 2-5 seconds
- **Cached Responses**: <1 second

### Memory Usage

- Models are loaded on-demand
- Automatic cleanup after use
- Minimal device storage impact

## Future Enhancements

### Planned Features

- **Offline Mode**: Local model deployment
- **Voice Customization**: Multiple voice options
- **Language Expansion**: Support for Afan Oromo
- **Context Memory**: Conversation history
- **Health Data Integration**: Personalized responses

### Model Updates

- Automatic model version updates
- Performance improvements
- New language support
- Enhanced accuracy

## Support

### Getting Help

1. **Test the Integration**: Use the test button first
2. **Check Console Logs**: Look for error details
3. **Verify Token**: Ensure API token is valid
4. **Monitor Usage**: Check Hugging Face dashboard

### Contact Information

- **Hugging Face Support**: https://huggingface.co/support
- **API Documentation**: https://huggingface.co/docs/api-inference
- **Model Information**: https://huggingface.co/mistralai/Voxtral-Mini-3B-2507

## Technical Details

### API Endpoints

- **Base URL**: `https://api-inference.huggingface.co/models`
- **Whisper Base**: `openai/whisper-base`
- **GPT-2**: `gpt2`
- **FastSpeech2**: `facebook/fastspeech2-en-ljspeech`

### Request Format

```json
{
  "inputs": "text_or_audio_data",
  "parameters": {
    "task": "automatic-speech-recognition",
    "language": "am",
    "max_new_tokens": 200,
    "temperature": 0.7
  }
}
```

### Response Format

```json
{
  "text": "transcribed_text",
  "generated_text": "ai_response"
}
```

## Security

### Data Privacy

- Audio data is processed securely
- No data is stored permanently
- API calls use HTTPS encryption
- Token is stored locally only

### Best Practices

- Keep your API token secure
- Monitor usage regularly
- Report any security concerns
- Update the app regularly

---

**Note**: This integration provides a powerful AI voice assistant experience while maintaining privacy and security. The fallback system ensures reliable functionality even when primary services are unavailable.
