import '../../../../core/network/api_client.dart';

class AuthRemoteDataSource {
  AuthRemoteDataSource(this.api);

  final ApiClient api;

  Future<Map<String, dynamic>> login(String identifier, String password) {
    return api.post('login', {'identifier': identifier, 'password': password});
  }

  Future<Map<String, dynamic>> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    required String confirmation,
  }) {
    return api.post('register', {
      'full_name': fullName,
      'email': email,
      'phone': phone,
      'password': password,
      'password_confirmation': confirmation,
      'terms_accepted': true,
      'privacy_accepted': true,
    });
  }

  Future<Map<String, dynamic>> googleLogin({
    required String idToken,
    String? phone,
    bool termsAccepted = false,
    bool privacyAccepted = false,
  }) {
    return api.post('google-login', {
      'id_token': idToken,
      'phone': ?phone,
      'terms_accepted': termsAccepted,
      'privacy_accepted': privacyAccepted,
    });
  }

  Future<Map<String, dynamic>> forgotPassword(String email) {
    return api.post('forgot-password', {'email': email});
  }

  Future<Map<String, dynamic>> me() {
    return api.get('me');
  }

  Future<Map<String, dynamic>> logout() {
    return api.post('logout', {});
  }
}
