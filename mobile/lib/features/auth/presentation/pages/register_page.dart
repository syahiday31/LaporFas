import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/errors/api_exception.dart';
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
  // Warna disesuaikan dengan desain Figma Register LaporFas.
  static const Color _pageBackground = Color(0xFFF5F8FF);
  static const Color _primaryBlue = Color(0xFF246BCE);
  static const Color _darkBlue = Color(0xFF1F4F91);
  static const Color _fieldBorder = Color(0xFF83A8FF);
  static const Color _hintColor = Color(0xFF6F8DBD);
  static const Color _textColor = Color(0xFF303846);

  static const String _cityAsset = 'assets/images/registerpage_city.svg';
  static const String _waveAsset = 'assets/images/registerpage_material.svg';

  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();

  late final TapGestureRecognizer _termsRecognizer;
  late final TapGestureRecognizer _privacyRecognizer;

  bool _accepted = false;
  bool _obscurePassword = true;
  bool _obscureConfirmation = true;

  @override
  void initState() {
    super.initState();
    _termsRecognizer = TapGestureRecognizer()..onTap = () => _legal('terms');
    _privacyRecognizer = TapGestureRecognizer()
      ..onTap = () => _legal('privacy');
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    _confirmation.dispose();
    _termsRecognizer.dispose();
    _privacyRecognizer.dispose();
    super.dispose();
  }

  void _legal(String kind) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => LegalDocumentPage(kind: kind)),
    );
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _register() async {
    FocusScope.of(context).unfocus();

    if (!_form.currentState!.validate()) return;

    if (!_accepted) {
      _showMessage(
        'Setujui Syarat dan Ketentuan serta Kebijakan Privasi terlebih dahulu.',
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
    } on ApiException catch (error) {
      _showMessage(error.message);
    } catch (error) {
      _showMessage('Pendaftaran gagal: $error');
    }
  }

  String? _validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Nama lengkap wajib diisi.';
    }
    return null;
  }

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    final emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
    if (email.isEmpty || !emailPattern.hasMatch(email)) {
      return 'Masukkan alamat email yang valid.';
    }
    return null;
  }

  String? _validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Nomor telepon wajib diisi.';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    final password = value ?? '';
    if (password.length < 8) {
      return 'Password minimal 8 karakter.';
    }
    if (!RegExp(r'^(?=.*[A-Za-z])(?=.*\d).+$').hasMatch(password)) {
      return 'Password harus mengandung huruf dan angka.';
    }
    return null;
  }

  String? _validateConfirmation(String? value) {
    if (value == null || value.isEmpty) {
      return 'Konfirmasi password wajib diisi.';
    }
    if (value != _password.text) {
      return 'Konfirmasi password tidak sama.';
    }
    return null;
  }

  Widget _inputField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required String? Function(String?) validator,
    TextInputType keyboardType = TextInputType.text,
    bool obscureText = false,
    VoidCallback? onToggleObscure,
    TextInputAction textInputAction = TextInputAction.next,
    Iterable<String>? autofillHints,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      textInputAction: textInputAction,
      autofillHints: autofillHints,
      validator: validator,
      style: const TextStyle(
        color: _textColor,
        fontSize: 13.5,
        fontWeight: FontWeight.w400,
      ),
      cursorColor: _primaryBlue,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(
          color: _textColor,
          fontSize: 13.5,
          fontWeight: FontWeight.w400,
        ),
        prefixIcon: Icon(icon, size: 18, color: _textColor),
        prefixIconConstraints: const BoxConstraints(
          minWidth: 47,
          minHeight: 48,
        ),
        suffixIcon: onToggleObscure == null
            ? null
            : IconButton(
                onPressed: onToggleObscure,
                splashRadius: 18,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints.tightFor(
                  width: 42,
                  height: 48,
                ),
                icon: Icon(
                  obscureText ? Icons.visibility : Icons.visibility_off,
                  size: 19,
                  color: _textColor,
                ),
              ),
        filled: true,
        fillColor: Colors.white,
        constraints: const BoxConstraints(minHeight: 50),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 14,
        ),
        errorStyle: const TextStyle(fontSize: 10.5, height: 1.1),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: _fieldBorder, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: _fieldBorder, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: _primaryBlue, width: 1.3),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1.2),
        ),
      ),
    );
  }

  Widget _header() {
    return SizedBox(
      height: 120,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Ilustrasi kota berada di sisi kanan seperti pada desain Figma.
          Positioned(
            top: 0,
            right: -23,
            child: SizedBox(
              width: 159,
              height: 121,
              child: SvgPicture.asset(
                _cityAsset,
                fit: BoxFit.contain,
                alignment: Alignment.topRight,
              ),
            ),
          ),
          // Gelombang biru-kuning menumpuk pada bagian bawah ilustrasi kota.
          Positioned(
            top: 77,
            right: -23,
            child: SizedBox(
              width: 140,
              height: 41,
              child: SvgPicture.asset(
                _waveAsset,
                fit: BoxFit.fill,
                alignment: Alignment.center,
              ),
            ),
          ),
          Positioned(top: 8, left: 0, child: BrandHeader(compact: true)),
          Positioned(
            top: 49,
            left: 0,
            right: 104,
            child: const Text(
              'Daftar Akun',
              maxLines: 1,
              overflow: TextOverflow.visible,
              style: TextStyle(
                color: _darkBlue,
                fontSize: 29,
                height: 1.12,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5,
              ),
            ),
          ),
          const Positioned(
            top: 88,
            left: 1,
            right: 105,
            child: Text(
              'Bergabunglah bersama kami\nUntuk menjaga fasilitas di lingkunganmu',
              maxLines: 2,
              style: TextStyle(
                color: _hintColor,
                fontSize: 10.5,
                height: 1.25,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _passwordGuidance() {
    return const Text(
      'Password harus memiliki minimal 8 karakter\ndengan kombinasi huruf dan angka',
      style: TextStyle(
        color: _hintColor,
        fontSize: 13,
        height: 1.2,
        fontWeight: FontWeight.w400,
      ),
    );
  }

  Widget _acceptanceRow() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          label: 'Persetujuan Syarat dan Ketentuan serta Kebijakan Privasi',
          checked: _accepted,
          child: InkWell(
            onTap: () => setState(() => _accepted = !_accepted),
            borderRadius: BorderRadius.circular(7),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              width: 25,
              height: 25,
              margin: const EdgeInsets.only(top: 1),
              decoration: BoxDecoration(
                color: _accepted ? _primaryBlue : Colors.white,
                border: Border.all(color: _fieldBorder, width: 1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: _accepted
                  ? const Icon(Icons.check, size: 18, color: Colors.white)
                  : null,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text.rich(
            TextSpan(
              style: const TextStyle(
                color: _textColor,
                fontSize: 12.5,
                height: 1.25,
              ),
              children: [
                const TextSpan(text: 'Saya menyetujui '),
                TextSpan(
                  text: 'Syarat dan Ketentuan',
                  style: const TextStyle(
                    color: _primaryBlue,
                    fontWeight: FontWeight.w700,
                  ),
                  recognizer: _termsRecognizer,
                ),
                const TextSpan(text: ' serta '),
                TextSpan(
                  text: 'kebijakan privasi',
                  style: const TextStyle(
                    color: _primaryBlue,
                    fontWeight: FontWeight.w700,
                  ),
                  recognizer: _privacyRecognizer,
                ),
                const TextSpan(text: ' yang berlaku'),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _footer() {
    return Center(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Sudah punya akun? ',
            style: TextStyle(color: _textColor, fontSize: 13, height: 1.2),
          ),
          InkWell(
            onTap: () => Navigator.pop(context),
            child: const Text(
              'Masuk',
              style: TextStyle(
                color: _primaryBlue,
                fontSize: 13,
                height: 1.2,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _pageBackground,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(23, 14, 23, 12),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: (constraints.maxHeight - 26)
                      .clamp(0, double.infinity)
                      .toDouble(),
                ),
                child: IntrinsicHeight(
                  child: Form(
                    key: _form,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _header(),
                        const SizedBox(height: 14),
                        _inputField(
                          controller: _name,
                          hint: 'Nama Lengkap',
                          icon: Icons.person,
                          validator: _validateName,
                          autofillHints: const [AutofillHints.name],
                        ),
                        const SizedBox(height: 6),
                        _inputField(
                          controller: _email,
                          hint: 'Email Aktif',
                          icon: Icons.email,
                          keyboardType: TextInputType.emailAddress,
                          validator: _validateEmail,
                          autofillHints: const [AutofillHints.email],
                        ),
                        const SizedBox(height: 6),
                        _inputField(
                          controller: _phone,
                          hint: 'Nomor Telepon',
                          icon: Icons.phone,
                          keyboardType: TextInputType.phone,
                          validator: _validatePhone,
                          autofillHints: const [AutofillHints.telephoneNumber],
                        ),
                        const SizedBox(height: 11),
                        const Text(
                          'Buat kata sandi akun anda',
                          style: TextStyle(
                            color: _hintColor,
                            fontSize: 13,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 8),
                        _inputField(
                          controller: _password,
                          hint: 'Password',
                          icon: Icons.lock,
                          obscureText: _obscurePassword,
                          onToggleObscure: () => setState(
                            () => _obscurePassword = !_obscurePassword,
                          ),
                          validator: _validatePassword,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.newPassword],
                        ),
                        const SizedBox(height: 6),
                        _inputField(
                          controller: _confirmation,
                          hint: 'Konfirmasi Password',
                          icon: Icons.lock,
                          obscureText: _obscureConfirmation,
                          onToggleObscure: () => setState(
                            () => _obscureConfirmation = !_obscureConfirmation,
                          ),
                          validator: _validateConfirmation,
                          textInputAction: TextInputAction.done,
                          autofillHints: const [AutofillHints.newPassword],
                        ),
                        const SizedBox(height: 9),
                        _passwordGuidance(),
                        const SizedBox(height: 18),
                        _acceptanceRow(),
                        const SizedBox(height: 9),
                        AnimatedBuilder(
                          animation: widget.controller,
                          builder: (context, child) {
                            return SizedBox(
                              height: 49,
                              width: double.infinity,
                              child: PrimaryButton(
                                label: 'Daftar',
                                loading: widget.controller.isLoading,
                                onPressed: widget.controller.isLoading
                                    ? null
                                    : _register,
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 14),
                        _footer(),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
