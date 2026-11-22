import 'package:flutter/material.dart';

import '../../../../core/errors/api_exception.dart';
import '../../../../shared/widgets/auth_text_field.dart';
import '../../../../shared/widgets/brand_header.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../providers/auth_controller.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key, required this.controller});
  final AuthController controller;
  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!_form.currentState!.validate()) return;
    try {
      await widget.controller.forgotPassword(_email.text.trim());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Jika email terdaftar, tautan pemulihan akan dikirim.',
            ),
          ),
        );
        Navigator.pop(context);
      }
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Tidak dapat menghubungi server: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(23),
        child: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const BrandHeader(center: true),
              const SizedBox(height: 35),
              const Text(
                'Lupa Password?',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              const Text(
                'Masukkan email akun untuk menerima tautan pemulihan.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              AuthTextField(
                controller: _email,
                hint: 'Email',
                icon: Icons.email,
                keyboardType: TextInputType.emailAddress,
                validator: (v) => v == null || !v.contains('@')
                    ? 'Masukkan email yang valid.'
                    : null,
              ),
              const SizedBox(height: 16),
              AnimatedBuilder(
                animation: widget.controller,
                builder: (context, child) => PrimaryButton(
                  label: 'Kirim Tautan',
                  loading: widget.controller.isLoading,
                  onPressed: _send,
                ),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Kembali ke Login'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
