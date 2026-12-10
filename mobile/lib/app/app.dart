import 'package:flutter/material.dart';

import 'theme/app_theme.dart';
import '../features/auth/presentation/pages/home_page.dart';
import '../features/auth/presentation/pages/login_page.dart';
import '../features/auth/presentation/providers/auth_controller.dart';
import '../core/network/api_client.dart';
import '../features/auth/domain/entities/auth_user.dart';
import '../features/reports/presentation/pages/warga_gate.dart';
import '../features/admin/presentation/pages/admin_page.dart';

class LaporFasApp extends StatelessWidget {
  const LaporFasApp({
    super.key,
    required this.controller,
    required this.apiClient,
  });
  final AuthController controller;
  final ApiClient apiClient;
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'LaporFas',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    home: AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        final AuthUser? user = controller.currentUser;
        if (user == null) {
          return LoginPage(controller: controller);
        }
        if (user.role == 'warga') {
          return WargaGate(
            key: ValueKey(user.id),
            controller: controller,
            user: user,
            apiClient: apiClient,
          );
        }
        if (user.role == 'admin') {
          return AdminPage(
            key: ValueKey(user.id),
            apiClient: apiClient,
            onLogout: controller.logout,
          );
        }
        return HomePage(controller: controller, user: user);
      },
    ),
  );
}
