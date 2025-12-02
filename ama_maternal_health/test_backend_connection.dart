import 'dart:convert';
import 'package:http/http.dart' as http;

void main() async {
  print('=== BACKEND CONNECTION TEST ===');

  // Test URLs
  final urls = [
    'http://localhost:3000/api/health',
    'http://10.0.2.2:3000/api/health',
    'http://127.0.0.1:3000/api/health',
  ];

  for (String url in urls) {
    print('\nTesting URL: $url');
    try {
      final response = await http.get(Uri.parse(url));
      print('Status: ${response.statusCode}');
      print('Response: ${response.body}');

      if (response.statusCode == 200) {
        print('✅ SUCCESS: Backend is accessible at $url');
        break;
      }
    } catch (e) {
      print('❌ FAILED: $e');
    }
  }

  // Test registration endpoint
  print('\n=== TESTING REGISTRATION ENDPOINT ===');
  final registerUrl = 'http://10.0.2.2:3000/api/auth/register';

  try {
    final response = await http.post(
      Uri.parse(registerUrl),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'email': 'test@example.com',
        'password': 'testpassword123',
        'fullName': 'Test User',
      }),
    );

    print('Registration Status: ${response.statusCode}');
    print('Registration Response: ${response.body}');

    if (response.statusCode == 201) {
      print('✅ SUCCESS: Registration endpoint is working');
    } else {
      print(
          '⚠️ Registration endpoint responded with status: ${response.statusCode}');
    }
  } catch (e) {
    print('❌ FAILED: Registration test failed - $e');
  }
}
