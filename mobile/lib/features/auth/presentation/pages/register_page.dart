import 'package:flutter/material.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/errors/api_exception.dart';
import '../../../../shared/widgets/auth_text_field.dart';
import '../../../../shared/widgets/brand_header.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../providers/auth_controller.dart';
import 'legal_document_page.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key, required this.controller});
  final AuthController controller;
  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController(),
      _email = TextEditingController(),
      _phone = TextEditingController(),
      _password = TextEditingController(),
      _confirmation = TextEditingController();
  bool _accepted = false;
  @override
  void dispose() {
    for (final c in [_name, _email, _phone, _password, _confirmation]) {
      c.dispose();
    }
    super.dispose();
  }

  void _legal(String kind) => Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => LegalDocumentPage(kind: kind)),
  );
  Future<void> _register() async {
    if (!_form.currentState!.validate()) return;
    if (!_accepted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Setujui syarat dan kebijakan privasi terlebih dahulu.',
          ),
        ),
      );
      return;
    }
    try {
      await widget.controller.register(
        fullName: _name.text.trim(),
        email: _email.text.trim(),
        phone: _phone.text.trim(),
        password: _password.text,
        confirmation: _confirmation.text,
      );
      if (mounted) Navigator.pop(context);
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Pendaftaran gagal: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          children: [
            const Align(
              alignment: Alignment.centerLeft,
              child: BrandHeader(compact: true),
            ),
            const SizedBox(height: 14),
            Expanded(
              child: Form(
                key: _form,
                child: ListView(
                  children: [
                    const Text(
                      'Buat Akun',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkBlue,
                      ),
                    ),
                    const SizedBox(height: 16),
                    AuthTextField(
                      controller: _name,
                      hint: 'Nama Lengkap',
                      icon: Icons.person,
                      validator: (v) => v == null || v.trim().isEmpty
                          ? 'Nama wajib diisi.'
                          : null,
                    ),
                    const SizedBox(height: 10),
                    AuthTextField(
                      controller: _email,
                      hint: 'Email',
                      icon: Icons.email,
                      keyboardType: TextInputType.emailAddress,
                      validator: (v) => v == null || !v.contains('@')
                          ? 'Email tidak valid.'
                          : null,
                    ),
                    const SizedBox(height: 10),
                    AuthTextField(
                      controller: _phone,
                      hint: 'Nomor Telepon',
                      icon: Icons.phone,
                      keyboardType: TextInputType.phone,
                      validator: (v) => v == null || v.trim().isEmpty
                          ? 'Nomor telepon wajib diisi.'
                          : null,
                    ),
                    const SizedBox(height: 10),
                    AuthTextField(
                      controller: _password,
                      hint: 'Password',
                      icon: Icons.lock,
                      password: true,
                      validator: (v) => v == null || v.length < 8
                          ? 'Password minimal 8 karakter.'
                          : null,
                    ),
                    const SizedBox(height: 10),
                    AuthTextField(
                      controller: _confirmation,
                      hint: 'Konfirmasi Password',
                      icon: Icons.lock_outline,
                      password: true,
                      validator: (v) => v != _password.text
                          ? 'Konfirmasi password tidak sama.'
                          : null,
                    ),
                    CheckboxListTile(
                      value: _accepted,
                      onChanged: (v) => setState(() => _accepted = v ?? false),
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      title: Wrap(
                        children: [
                          const Text('Saya menyetujui '),
                          InkWell(
                            onTap: () => _legal('terms'),
                            child: const Text(
                              'Syarat dan Ketentuan',
                              style: TextStyle(color: AppColors.primary),
                            ),
                          ),
                          const Text(' serta '),
                          InkWell(
                            onTap: () => _legal('privacy'),
                            child: const Text(
                              'Kebijakan Privasi',
                              style: TextStyle(color: AppColors.primary),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            AnimatedBuilder(
              animation: widget.controller,
              builder: (context, child) => PrimaryButton(
                label: 'Daftar',
                loading: widget.controller.isLoading,
                onPressed: _register,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
