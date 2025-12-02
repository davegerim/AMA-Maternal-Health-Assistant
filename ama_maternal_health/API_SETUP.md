# Addis Assistant API Setup Guide

## Overview

The AMA Maternal Health app uses the Addis Assistant API for AI-powered voice interactions in Amharic. This guide will help you set up the API key and get the voice assistant working.

## Current Issue

The app is currently showing "Addis Assistant API is not working" because the API key is not configured or is invalid.

## Setup Steps

### 1. Get Your API Key

1. Visit the Addis Assistant API website: https://addisassistant.com/api
2. Sign up for an account
3. Generate an API key for your application
4. Copy the API key (it should look like: `sk_xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx`)

### 2. Configure the API Key

1. Open the file: `lib/services/api_config.dart`
2. Find this line:
   ```dart
   static const String apiKey = 'YOUR_VALID_API_KEY_HERE';
   ```
3. Replace `'YOUR_VALID_API_KEY_HERE'` with your actual API key:
   ```dart
   static const String apiKey = 'sk_your_actual_api_key_here';
   ```

### 3. Test the Configuration

1. Run the app
2. Go to the Voice Assistant screen
3. Click the "Test API" button
4. You should see "✅ Addis Assistant API is working!" if everything is configured correctly

## Troubleshooting

### If you still get "API is not working":

1. **Check your internet connection** - The app will test this first
2. **Verify your API key** - Make sure it's copied correctly without extra spaces
3. **Check API key permissions** - Ensure your key has access to the required endpoints
4. **Contact Addis Assistant support** - If the API key is valid but still not working

### Common Error Messages:

- **401 Unauthorized**: Invalid API key - check your key
- **404 Not Found**: API endpoint doesn't exist - contact support
- **403 Forbidden**: API key doesn't have required permissions
- **429 Rate Limited**: Too many requests - wait and try again
- **500 Server Error**: Addis Assistant API is experiencing issues

## API Endpoints Used

The app uses these Addis Assistant API endpoints:

- `POST /chat_generate` - Generate AI responses
- `POST /speech_to_text` - Convert speech to text
- `POST /text_to_speech` - Convert text to speech

## Fallback Mode

If the API is not available, the app will automatically use local fallback responses in Amharic. These are pre-written responses for common pregnancy-related questions.

## Support

If you continue to have issues:

1. Check the console logs for detailed error messages
2. Contact Addis Assistant support for API-related issues
3. Check the app's GitHub repository for updates

## Security Note

Never commit your API key to version control. The `api_config.dart` file should be added to `.gitignore` in production environments, and API keys should be stored securely (e.g., using environment variables or secure storage).
