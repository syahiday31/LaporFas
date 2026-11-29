import 'package:flutter/foundation.dart';

import '../../../../core/errors/api_exception.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthController extends ChangeNotifier {
  AuthController(this.repository);

  final AuthRepository repository;

  AuthUser? currentUser;

  bool isLoading = false;

  void updateCurrentUser(AuthUser user) {
    currentUser = user;
    notifyListeners();
  }

  Future<void> restoreSession() async {
    if (!await repository.hasToken()) return;

    try {
      currentUser = await repository.restoreSession();
    } on ApiException catch (error) {
      if (error.statusCode == 401 || error.statusCode == 403) {
        await repository.clearSession();
      }
    } catch (_) {
      // Kegagalan jaringan sementara tidak menghapus token.
    }

    notifyListeners();
  }

  Future<void> login({
    required String identifier,
    required String password,
  }) async {
    isLoading = true;
    notifyListeners();

    try {
      currentUser = await repository.login(
        identifier: identifier,
        password: password,
      );
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    required String confirmation,
  }) async {
    isLoading = true;
    notifyListeners();

    try {
      currentUser = await repository.register(
        fullName: fullName,
        email: email,
        phone: phone,
        password: password,
        confirmation: confirmation,
      );
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> googleLogin(
    String idToken, {
    String? phone,
    bool termsAccepted = false,
    bool privacyAccepted = false,
  }) async {
    isLoading = true;
    notifyListeners();

    try {
      currentUser = await repository.googleLogin(
        idToken: idToken,
        phone: phone,
        termsAccepted: termsAccepted,
        privacyAccepted: privacyAccepted,
      );
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> forgotPassword(String email) async {
    await repository.forgotPassword(email);
  }

  Future<void> logout() async {
    isLoading = true;
    notifyListeners();

    try {
      await repository.logout();
    } finally {
      currentUser = null;
      isLoading = false;
      notifyListeners();
    }
  }
}
