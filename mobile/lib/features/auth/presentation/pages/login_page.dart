import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../../core/config/api_config.dart';
import '../../../../core/errors/api_exception.dart';
import '../../../../shared/widgets/auth_text_field.dart';
import '../../../../shared/widgets/brand_header.dart';
import '../../../../shared/widgets/city_wave.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../providers/auth_controller.dart';
import 'forgot_password_page.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, required this.controller});
  final AuthController controller;
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _form = GlobalKey<FormState>();
  final _identifier = TextEditingController();
  final _password = TextEditingController();
  @override
  void dispose() {
    _identifier.dispose();
    _password.dispose();
    super.dispose();
  }

  void _message(String value) {
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(value)));
    }
  }

  Future<void> _login() async {
    if (!_form.currentState!.validate()) return;
    try {
      await widget.controller.login(
        identifier: _identifier.text.trim(),
        password: _password.text,
      );
    } on ApiException catch (e) {
      _message(e.message);
    } catch (e) {
      _message('Tidak dapat terhubung ke server: $e');
    }
  }

  Future<void> _googleLogin() async {
    if (ApiConfig.googleServerClientId.isEmpty) {
      _message('Google OAuth Client ID belum dikonfigurasi.');
      return;
    }
    try {
      final account = await GoogleSignIn.instance.authenticate();
      final token = account.authentication.idToken;
      if (token == null || token.isEmpty) {
        _message('Google tidak memberikan ID Token.');
        return;
      }
      await widget.controller.googleLogin(token);
    } on ApiException catch (e) {
      _message(e.message);
    } catch (e) {
      _message('Google Sign-In gagal: $e');
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: LayoutBuilder(
        builder: (context, box) => SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(23, 22, 23, 20),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: box.maxHeight - 42),
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const BrandHeader(center: true),
                  const SizedBox(height: 14),
                  const CityWave(height: 90),
                  const SizedBox(height: 17),
                  AuthTextField(
                    controller: _identifier,
                    hint: 'Nomor Telepon atau Email',
                    icon: Icons.person,
                    keyboardType: TextInputType.emailAddress,
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Masukkan email atau nomor telepon.'
                        : null,
                  ),
                  const SizedBox(height: 11),
                  AuthTextField(
                    controller: _password,
                    hint: 'Password',
                    icon: Icons.lock,
                    password: true,
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Password wajib diisi.' : null,
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              ForgotPasswordPage(controller: widget.controller),
                        ),
                      ),
                      child: const Text('Lupa Password?'),
                    ),
                  ),
                  AnimatedBuilder(
                    animation: widget.controller,
                    builder: (context, child) => PrimaryButton(
                      label: 'Masuk',
                      loading: widget.controller.isLoading,
                      onPressed: _login,
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 14),
                    child: Row(
                      children: [
                        Expanded(child: Divider()),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 12),
                          child: Text('atau'),
                        ),
                        Expanded(child: Divider()),
                      ],
                    ),
                  ),
                  OutlinedButton(
                    onPressed: widget.controller.isLoading
                        ? null
                        : _googleLogin,
                    child: const Text('G  Masuk dengan Google'),
                  ),
                  const SizedBox(height: 18),
                  Wrap(
                    alignment: WrapAlignment.center,
                    children: [
                      const Text('Belum punya akun? '),
                      TextButton(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                RegisterPage(controller: widget.controller),
                          ),
                        ),
                        child: const Text('Daftar Sekarang'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
