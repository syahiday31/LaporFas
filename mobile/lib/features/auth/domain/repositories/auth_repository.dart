import '../entities/auth_user.dart';

abstract interface class AuthRepository {
  Future<AuthUser> login({
    required String identifier,
    required String password,
  });

  Future<AuthUser> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    required String confirmation,
  });

  Future<AuthUser> googleLogin(String idToken);

  Future<void> forgotPassword(String email);

  Future<AuthUser> restoreSession();

  Future<void> logout();

  Future<void> clearSession();

  Future<bool> hasToken();
}
