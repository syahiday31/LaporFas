import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'legal_document_page.dart';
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

  Future<_GoogleRegistrationData?> _completeGoogleProfile() async {
    final phoneController = TextEditingController();
    var termsAccepted = false;
    var privacyAccepted = false;

    final result = await showDialog<_GoogleRegistrationData>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Lengkapi Profil'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Kami memerlukan nomor telepon untuk melengkapi akun LaporFas kamu.',
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Nomor Telepon',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: termsAccepted,
                  onChanged: (value) => setDialogState(
                    () => termsAccepted = value ?? false,
                  ),
                  title: const Text(
                    'Saya menyetujui Syarat dan Ketentuan.',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const LegalDocumentPage(kind: 'terms'),
                    ),
                  ),
                  child: const Text('Baca Syarat dan Ketentuan'),
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: privacyAccepted,
                  onChanged: (value) => setDialogState(
                    () => privacyAccepted = value ?? false,
                  ),
                  title: const Text(
                    'Saya menyetujui Kebijakan Privasi.',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const LegalDocumentPage(kind: 'privacy'),
                    ),
                  ),
                  child: const Text('Baca Kebijakan Privasi'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                if (phoneController.text.trim().length < 8 ||
                    !termsAccepted ||
                    !privacyAccepted) {
                  return;
                }
                Navigator.pop(
                  dialogContext,
                  _GoogleRegistrationData(
                    phone: phoneController.text.trim(),
                    termsAccepted: termsAccepted,
                    privacyAccepted: privacyAccepted,
                  ),
                );
              },
              child: const Text('Lanjutkan'),
            ),
          ],
        ),
      ),
    );

    phoneController.dispose();
    return result;
  }

  Future<void> _googleLogin() async {
    if (ApiConfig.googleServerClientId.isEmpty) {
      _message('Google Client ID belum dikonfigurasi.');
      return;
    }
    try {
      final account = await GoogleSignIn.instance.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        _message('ID Token Google tidak ditemukan.');
        return;
      }

      try {
        await widget.controller.googleLogin(idToken);
      } on ApiException catch (error) {
        if (error.code != 'PHONE_REQUIRED') rethrow;

        final details = await _completeGoogleProfile();
        if (details == null) return;

        await widget.controller.googleLogin(
          idToken,
          phone: details.phone,
          termsAccepted: details.termsAccepted,
          privacyAccepted: details.privacyAccepted,
        );
      }
    } on ApiException catch (error) {
      _message(error.message);
    } catch (error) {
      _message('Google Sign-In gagal: $error');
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

class _GoogleRegistrationData {
  const _GoogleRegistrationData({
    required this.phone,
    required this.termsAccepted,
    required this.privacyAccepted,
  });

  final String phone;
  final bool termsAccepted;
  final bool privacyAccepted;
}
