import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'api_config.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  String? _authToken;
  String? _userId;

  // Base URL for the NestJS backend - dynamically determined based on platform
  static String get baseUrl {
    final url = ApiConfig.nestBaseUrl;
    print('API Service using baseUrl: $url');
    return url;
  }

  // Fallback URL for web mode
  static String get webBaseUrl => ApiConfig.webBaseUrl;

  // Auth endpoints
  static const String loginEndpoint = '/auth/login';
  static const String registerEndpoint = '/auth/register';
  static const String verifyEmailEndpoint = '/auth/verify-email';
  static const String resendOtpEndpoint = '/auth/resend-otp';
  static const String meEndpoint = '/auth/me';

  // Maternal health endpoints
  static const String maternalProfileEndpoint = '/maternal-health/profile';
  static const String healthAssessmentEndpoint =
      '/maternal-health/health-assessment';
  static const String pregnancyProgressEndpoint =
      '/maternal-health/pregnancy-progress';
  static const String riskAssessmentEndpoint =
      '/maternal-health/risk-assessment';

  void setAuthToken(String token) {
    _authToken = token;
  }

  void setUserId(String userId) {
    _userId = userId;
  }

  String? get authToken => _authToken;
  String? get userId => _userId;

  Future<Map<String, String>> get _headers async {
    final headers = {
      'Content-Type': 'application/json',
    };

    if (_authToken != null) {
      headers['Authorization'] = 'Bearer $_authToken';
    }

    return headers;
  }

  // Authentication Methods
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      print('Attempting login for: $email');
      print('Login URL: $baseUrl$loginEndpoint');

      final response = await http.post(
        Uri.parse('$baseUrl$loginEndpoint'),
        headers: await _headers,
        body: json.encode({
          'email': email,
          'password': password,
        }),
      );

      print('Login response status: ${response.statusCode}');
      print('Login response body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(response.body);

        // Handle both direct response and nested data structure
        final responseData = data['data'] ?? data;

        if (responseData['access_token'] == null) {
          throw Exception('Invalid response: access_token not found');
        }

        setAuthToken(responseData['access_token']);
        setUserId(responseData['id']);

        // Save to SharedPreferences
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', responseData['access_token']);
        await prefs.setString('user_id', responseData['id']);
        await prefs.setString('user_email', email);
        await prefs.setBool('is_logged_in', true);

        return data;
      } else {
        final error = json.decode(response.body);
        throw Exception(error['message'] ?? 'Login failed');
      }
    } catch (e) {
      throw Exception('Login failed: $e');
    }
  }

  Future<Map<String, dynamic>> register(
      String email, String password, String fullName) async {
    try {
      print('=== REGISTRATION DEBUG ===');
      print('Email: $email');
      print('Full Name: $fullName');
      print('Registration URL: $baseUrl$registerEndpoint');
      print('Headers: ${await _headers}');
      print('Platform: ${kIsWeb ? "Web" : "Mobile"}');
      print('Base URL: $baseUrl');

      final response = await http.post(
        Uri.parse('$baseUrl$registerEndpoint'),
        headers: await _headers,
        body: json.encode({
          'email': email,
          'password': password,
          'fullName': fullName,
        }),
      );

      print('Registration response status: ${response.statusCode}');
      print('Registration response body: ${response.body}');

      if (response.statusCode == 201) {
        final data = json.decode(response.body);
        setUserId(data['userId']);

        // Save to SharedPreferences
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user_id', data['userId']);
        await prefs.setString('user_email', email);
        await prefs.setString('user_name', fullName);

        print('Registration successful! User ID: ${data['userId']}');
        return data;
      } else {
        final error = json.decode(response.body);
        print('Registration failed with status: ${response.statusCode}');
        print('Error response: $error');
        throw Exception(error['message'] ?? 'Registration failed');
      }
    } catch (e) {
      print('Registration exception: $e');
      if (e.toString().contains('SocketException') ||
          e.toString().contains('Connection refused') ||
          e.toString().contains('Failed host lookup')) {
        throw Exception(
            'Cannot connect to server. Please check if the backend is running and accessible.');
      }
      throw Exception('Registration failed: $e');
    }
  }

  Future<Map<String, dynamic>> verifyEmail(String userId, String otp) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl$verifyEmailEndpoint'),
        headers: await _headers,
        body: json.encode({
          'userId': userId,
          'otp': otp,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(response.body);

        // Set user as verified
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('email_verified', true);

        return data;
      } else {
        final error = json.decode(response.body);
        throw Exception(error['message'] ?? 'Email verification failed');
      }
    } catch (e) {
      throw Exception('Email verification failed: $e');
    }
  }

  Future<Map<String, dynamic>> resendOTP(String email) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl$resendOtpEndpoint'),
        headers: await _headers,
        body: json.encode({
          'email': email,
        }),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        final error = json.decode(response.body);
        throw Exception(error['message'] ?? 'Failed to resend OTP');
      }
    } catch (e) {
      throw Exception('Failed to resend OTP: $e');
    }
  }

  Future<Map<String, dynamic>> getCurrentUser() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl$meEndpoint'),
        headers: await _headers,
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to get user info');
      }
    } catch (e) {
      throw Exception('Failed to get user info: $e');
    }
  }

  Future<Map<String, dynamic>> getUserProfile() async {
    try {
      // First get the current user to get the user ID
      final userData = await getCurrentUser();
      if (userData['user'] == null || userData['user']['sub'] == null) {
        throw Exception('User ID not found');
      }

      final userId = userData['user']['sub'];

      // Get user profile by user ID
      final response = await http.get(
        Uri.parse('$baseUrl/profile/user/$userId'),
        headers: await _headers,
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to get user profile');
      }
    } catch (e) {
      throw Exception('Failed to get user profile: $e');
    }
  }

  Future<Map<String, dynamic>> getMyProfile() async {
    try {
      print('Making request to: $baseUrl/profile/me');
      print('Headers: ${await _headers}');

      final response = await http.get(
        Uri.parse('$baseUrl/profile/me'),
        headers: await _headers,
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('Parsed profile data: $data');
        return data;
      } else {
        print(
            'Failed to get profile. Status: ${response.statusCode}, Body: ${response.body}');
        throw Exception('Failed to get my profile');
      }
    } catch (e) {
      print('Exception in getMyProfile: $e');
      throw Exception('Failed to get my profile: $e');
    }
  }

  // Maternal Health Methods
  Future<Map<String, dynamic>> createMaternalProfile(
      Map<String, dynamic> profileData) async {
    try {
      // Add userId to the profile data
      final requestData = {
        ...profileData,
        'userId': _userId,
      };

      final response = await http.post(
        Uri.parse('$baseUrl$maternalProfileEndpoint'),
        headers: await _headers,
        body: json.encode(requestData),
      );

      if (response.statusCode == 201) {
        final data = json.decode(response.body);

        // Save profile data to SharedPreferences
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('has_completed_onboarding', true);
        await prefs.setBool('is_logged_in', true);

        return data;
      } else {
        final error = json.decode(response.body);
        throw Exception(error['message'] ?? 'Failed to create profile');
      }
    } catch (e) {
      throw Exception('Failed to create profile: $e');
    }
  }

  Future<Map<String, dynamic>> getMaternalProfile() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl$maternalProfileEndpoint'),
        headers: await _headers,
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to get profile');
      }
    } catch (e) {
      throw Exception('Failed to get profile: $e');
    }
  }

  Future<Map<String, dynamic>> updateMaternalProfile(
      Map<String, dynamic> updateData) async {
    try {
      final response = await http.patch(
        Uri.parse('$baseUrl$maternalProfileEndpoint'),
        headers: await _headers,
        body: json.encode(updateData),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        final error = json.decode(response.body);
        throw Exception(error['message'] ?? 'Failed to update profile');
      }
    } catch (e) {
      throw Exception('Failed to update profile: $e');
    }
  }

  Future<Map<String, dynamic>> createHealthAssessment(
      Map<String, dynamic> assessmentData) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl$healthAssessmentEndpoint'),
        headers: await _headers,
        body: json.encode(assessmentData),
      );

      if (response.statusCode == 201) {
        return json.decode(response.body);
      } else {
        final error = json.decode(response.body);
        throw Exception(error['message'] ?? 'Failed to create assessment');
      }
    } catch (e) {
      throw Exception('Failed to create assessment: $e');
    }
  }

  Future<List<Map<String, dynamic>>> getHealthAssessments(
      {int limit = 10}) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl$healthAssessmentEndpoint?limit=$limit'),
        headers: await _headers,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.cast<Map<String, dynamic>>();
      } else {
        throw Exception('Failed to get assessments');
      }
    } catch (e) {
      throw Exception('Failed to get assessments: $e');
    }
  }

  Future<Map<String, dynamic>> getPregnancyProgress() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl$pregnancyProgressEndpoint'),
        headers: await _headers,
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to get pregnancy progress');
      }
    } catch (e) {
      throw Exception('Failed to get pregnancy progress: $e');
    }
  }

  Future<Map<String, dynamic>> getRiskAssessment() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl$riskAssessmentEndpoint'),
        headers: await _headers,
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to get risk assessment');
      }
    } catch (e) {
      throw Exception('Failed to get risk assessment: $e');
    }
  }

  Future<bool> hasMaternalProfile() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl$maternalProfileEndpoint'),
        headers: await _headers,
      );

      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // Utility Methods
  Future<void> logout() async {
    _authToken = null;
    _userId = null;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_logged_in', false);
    await prefs.remove('auth_token');
    await prefs.remove('user_id');
    await prefs.remove('user_email');
    await prefs.remove('user_name');
    await prefs.remove('email_verified');
  }

  Future<void> loadStoredAuth() async {
    final prefs = await SharedPreferences.getInstance();
    _authToken = prefs.getString('auth_token');
    _userId = prefs.getString('user_id');
  }

  bool get isLoggedIn => _authToken != null;
}
