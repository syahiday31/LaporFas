import '../../../../core/storage/token_storage.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({required this.remote, required this.storage});

  final AuthRemoteDataSource remote;
  final TokenStorage storage;

  @override
  Future<AuthUser> login({
    required String identifier,
    required String password,
  }) async {
    final response = await remote.login(identifier, password);

    return _saveSession(response);
  }

  @override
  Future<AuthUser> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    required String confirmation,
  }) async {
    final response = await remote.register(
      fullName: fullName,
      email: email,
      phone: phone,
      password: password,
      confirmation: confirmation,
    );

    return AuthUser.fromApiResponse(response);
  }

  @override
  Future<AuthUser> googleLogin({
    required String idToken,
    String? phone,
    bool termsAccepted = false,
    bool privacyAccepted = false,
  }) async {
    final response = await remote.googleLogin(
      idToken: idToken,
      phone: phone,
      termsAccepted: termsAccepted,
      privacyAccepted: privacyAccepted,
    );

    return _saveSession(response);
  }

  @override
  Future<void> forgotPassword(String email) async {
    await remote.forgotPassword(email);
  }

  @override
  Future<AuthUser> restoreSession() async {
    final response = await remote.me();

    return AuthUser.fromApiResponse(response);
  }

  @override
  Future<void> logout() async {
    try {
      await remote.logout();
    } finally {
      await storage.deleteToken();
    }
  }

  @override
  Future<void> clearSession() async {
    await storage.deleteToken();
  }

  @override
  Future<bool> hasToken() async {
    final token = await storage.getToken();
    return token != null && token.isNotEmpty;
  }

  Future<AuthUser> _saveSession(Map<String, dynamic> response) async {
    final data = response['data'];

    if (data is! Map || data['token'] == null) {
      throw const FormatException('Token autentikasi tidak ditemukan.');
    }

    await storage.saveToken(data['token'].toString());

    return AuthUser.fromApiResponse(response);
  }
}
