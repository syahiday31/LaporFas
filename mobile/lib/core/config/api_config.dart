class ApiConfig {
  // Android Emulator
  // Gunakan IP laptop jika menjalankan aplikasi di HP fisik.
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000/api',
  );

  // OAuth Web Client ID dari Google Cloud Console.
  static const String googleServerClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
  );

  // Endpoint Google harus tersedia di backend Laravel.
  static const String googleLoginPath = 'google-login';
}
