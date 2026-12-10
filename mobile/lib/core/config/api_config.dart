import 'package:flutter/foundation.dart';

class ApiConfig {
  // API Laravel
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: kIsWeb
        ? 'http://localhost:8000/api'
        : 'http://10.0.2.2:8000/api',
  );

  // OAuth Client ID untuk Google Sign-In Web
  static const String googleWebClientId = String.fromEnvironment(
    'GOOGLE_WEB_CLIENT_ID',
  );

  // OAuth Server Client ID untuk Android
  static const String googleServerClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
  );

  static const String googleLoginPath = 'google-login';
}
