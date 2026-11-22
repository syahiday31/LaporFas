import 'package:flutter/material.dart';

import 'theme/app_theme.dart';
import '../features/auth/presentation/pages/home_page.dart';
import '../features/auth/presentation/pages/login_page.dart';
import '../features/auth/presentation/providers/auth_controller.dart';

class LaporFasApp extends StatelessWidget {
  const LaporFasApp({super.key, required this.controller});
  final AuthController controller;
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'LaporFas',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    home: AnimatedBuilder(
      animation: controller,
      builder: (context, child) => controller.currentUser == null
          ? LoginPage(controller: controller)
          : HomePage(controller: controller, user: controller.currentUser!),
    ),
  );
}
