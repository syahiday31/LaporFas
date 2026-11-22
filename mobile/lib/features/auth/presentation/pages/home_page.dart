import 'package:flutter/material.dart';

import '../../../../app/theme/app_theme.dart';
import '../../domain/entities/auth_user.dart';
import '../providers/auth_controller.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.controller, required this.user});
  final AuthController controller;
  final AuthUser user;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('LaporFas'),
      actions: [
        IconButton(
          onPressed: () async {
            try {
              await controller.logout();
            } catch (e) {
              if (context.mounted) {
                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text(e.toString())));
              }
            }
          },
          icon: const Icon(Icons.logout),
        ),
      ],
    ),
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.verified_user_outlined,
              size: 65,
              color: AppColors.primary,
            ),
            const SizedBox(height: 18),
            Text(
              'Selamat Datang, ${user.fullName}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(user.email),
            Text('Role: ${user.role}'),
            const SizedBox(height: 20),
            const Text('Autentikasi LaporFas berhasil.'),
          ],
        ),
      ),
    ),
  );
}
