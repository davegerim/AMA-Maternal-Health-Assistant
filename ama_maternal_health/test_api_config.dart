import 'package:flutter/foundation.dart';
import 'lib/services/api_config.dart';

void main() {
  print('=== API CONFIGURATION TEST ===');
  print('kIsWeb: $kIsWeb');
  print('nestBaseUrl: ${ApiConfig.nestBaseUrl}');
  print(
      'Expected URL for registration: ${ApiConfig.nestBaseUrl}/auth/register');
}
