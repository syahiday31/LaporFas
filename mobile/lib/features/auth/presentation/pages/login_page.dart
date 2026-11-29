import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../../core/config/api_config.dart';
import '../../../../core/errors/api_exception.dart';
import '../../../../shared/widgets/brand_header.dart';
import '../providers/auth_controller.dart';
import 'forgot_password_page.dart';
import 'legal_document_page.dart';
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

  static const _primaryBlue = Color(0xFF286BCE);
  static const _linkBlue = Color(0xFF075CC8);
  static const _textColor = Color(0xFF303847);
  static const _borderBlue = Color(0xFF83AAFF);

  @override
  void dispose() {
    _identifier.dispose();
    _password.dispose();
    super.dispose();
  }

  void _message(String value) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value)));
  }

  Future<void> _login() async {
    if (!_form.currentState!.validate()) return;

    try {
      await widget.controller.login(
        identifier: _identifier.text.trim(),
        password: _password.text,
      );
    } on ApiException catch (error) {
      _message(error.message);
    } catch (error) {
      _message('Tidak dapat terhubung ke server: $error');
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
                  onChanged: (value) {
                    setDialogState(() => termsAccepted = value ?? false);
                  },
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
                  onChanged: (value) {
                    setDialogState(() => privacyAccepted = value ?? false);
                  },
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
    final clientId = kIsWeb
        ? ApiConfig.googleWebClientId
        : ApiConfig.googleServerClientId;
    if (clientId.isEmpty) {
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
  Widget build(BuildContext context) {
    // Deteksi keyboard secara langsung dari MediaQuery.
    final isKeyboardVisible = MediaQuery.viewInsetsOf(context).bottom > 0;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final headerHeight = constraints.maxHeight * 0.35;

            return SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _LoginHeader(
                    height: headerHeight,
                    hideTagline: isKeyboardVisible,
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(23, 63, 23, 20),
                    child: Form(
                      key: _form,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _LoginTextField(
                            controller: _identifier,
                            hint: 'Nomor Telepon atau Email',
                            icon: Icons.person,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            validator: (value) =>
                                value == null || value.trim().isEmpty
                                ? 'Masukkan email atau nomor telepon.'
                                : null,
                          ),
                          const SizedBox(height: 14),
                          _LoginTextField(
                            controller: _password,
                            hint: 'Password',
                            icon: Icons.lock,
                            password: true,
                            textInputAction: TextInputAction.done,
                            onFieldSubmitted: (_) => _login(),
                            validator: (value) => value == null || value.isEmpty
                                ? 'Password wajib diisi.'
                                : null,
                          ),
                          SizedBox(
                            height: 34,
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ForgotPasswordPage(
                                      controller: widget.controller,
                                    ),
                                  ),
                                ),
                                style: TextButton.styleFrom(
                                  foregroundColor: _linkBlue,
                                  padding: EdgeInsets.zero,
                                  minimumSize: Size.zero,
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  visualDensity: VisualDensity.compact,
                                ),
                                child: const Text(
                                  'Lupa Password?',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 5),
                          AnimatedBuilder(
                            animation: widget.controller,
                            builder: (context, child) => SizedBox(
                              height: 52,
                              child: ElevatedButton(
                                onPressed: widget.controller.isLoading
                                    ? null
                                    : _login,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: _primaryBlue,
                                  foregroundColor: Colors.white,
                                  disabledBackgroundColor: _primaryBlue
                                      .withValues(alpha: 0.65),
                                  elevation: 0,
                                  padding: EdgeInsets.zero,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(28),
                                    side: const BorderSide(
                                      color: _borderBlue,
                                      width: 1,
                                    ),
                                  ),
                                ),
                                child: widget.controller.isLoading
                                    ? const SizedBox(
                                        width: 21,
                                        height: 21,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : const Text(
                                        'Masuk',
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                              ),
                            ),
                          ),
                          SizedBox(
                            height: 32,
                            child: Row(
                              children: [
                                const Expanded(
                                  child: Divider(
                                    color: _borderBlue,
                                    thickness: 1,
                                    height: 1,
                                  ),
                                ),
                                const Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 8),
                                  child: Text(
                                    'atau',
                                    style: TextStyle(
                                      color: Color(0xFF7894C5),
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                                const Expanded(
                                  child: Divider(
                                    color: _borderBlue,
                                    thickness: 1,
                                    height: 1,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          AnimatedBuilder(
                            animation: widget.controller,
                            builder: (context, child) => SizedBox(
                              height: 52,
                              child: OutlinedButton(
                                onPressed: widget.controller.isLoading
                                    ? null
                                    : _googleLogin,
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: const Color(0xFF174D96),
                                  backgroundColor: Colors.white,
                                  padding: EdgeInsets.zero,
                                  side: const BorderSide(
                                    color: _primaryBlue,
                                    width: 1,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(26),
                                  ),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    _GoogleLogo(),
                                    SizedBox(width: 12),
                                    Text(
                                      'Masuk dengan Google',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Wrap(
                            alignment: WrapAlignment.center,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              const Text(
                                'Belum punya akun? ',
                                style: TextStyle(
                                  color: _textColor,
                                  fontSize: 14,
                                ),
                              ),
                              TextButton(
                                onPressed: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => RegisterPage(
                                      controller: widget.controller,
                                    ),
                                  ),
                                ),
                                style: TextButton.styleFrom(
                                  foregroundColor: _linkBlue,
                                  padding: EdgeInsets.zero,
                                  minimumSize: Size.zero,
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  visualDensity: VisualDensity.compact,
                                ),
                                child: const Text(
                                  'Daftar Sekarang',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _LoginHeader extends StatelessWidget {
  const _LoginHeader({required this.height, required this.hideTagline});

  final double height;
  final bool hideTagline;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          const Positioned.fill(child: ColoredBox(color: Color(0xFFF4F7FD))),

          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 61,
            child: SvgPicture.asset(
              'assets/images/loginpage_city.svg',
              fit: BoxFit.fill,
            ),
          ),

          Positioned(
            left: 0,
            right: 0,
            bottom: -25,
            height: 47,
            child: SvgPicture.asset(
              'assets/images/loginpage_material.svg',
              fit: BoxFit.fill,
            ),
          ),

          Positioned.fill(
            child: Align(
              alignment: const Alignment(0, -0.3),
              child: BrandHeader(center: true, hideTagline: hideTagline),
            ),
          ),
        ],
      ),
    );
  }
}

class _LoginTextField extends StatelessWidget {
  const _LoginTextField({
    required this.controller,
    required this.hint,
    required this.icon,
    this.password = false,
    this.keyboardType,
    this.textInputAction,
    this.onFieldSubmitted,
    this.validator,
  });

  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final bool password;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onFieldSubmitted;
  final String? Function(String?)? validator;

  static const _borderColor = Color(0xFF83AAFF);
  static const _fieldTextColor = Color(0xFF303847);

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(15),
      borderSide: const BorderSide(color: _borderColor, width: 1),
    );

    return TextFormField(
      controller: controller,
      obscureText: password,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      onFieldSubmitted: onFieldSubmitted,
      validator: validator,
      style: const TextStyle(
        color: _fieldTextColor,
        fontSize: 14,
        fontWeight: FontWeight.w400,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(
          color: _fieldTextColor,
          fontSize: 14,
          fontWeight: FontWeight.w400,
        ),
        isDense: true,
        constraints: const BoxConstraints(minHeight: 52),
        contentPadding: const EdgeInsets.symmetric(vertical: 15),
        prefixIcon: Padding(
          padding: const EdgeInsets.only(left: 15, right: 11),
          child: Icon(icon, size: 18, color: _fieldTextColor),
        ),
        prefixIconConstraints: const BoxConstraints(
          minWidth: 48,
          minHeight: 52,
        ),
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: const BorderSide(color: Color(0xFF4C8BFA), width: 1.2),
        ),
        errorBorder: border.copyWith(
          borderSide: const BorderSide(color: Color(0xFFD84B4B), width: 1),
        ),
        focusedErrorBorder: border.copyWith(
          borderSide: const BorderSide(color: Color(0xFFD84B4B), width: 1.2),
        ),
        errorStyle: const TextStyle(fontSize: 11, height: 1.1),
      ),
    );
  }
}

class _GoogleLogo extends StatelessWidget {
  const _GoogleLogo();

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (bounds) => const SweepGradient(
        colors: [
          Color(0xFF4285F4),
          Color(0xFF34A853),
          Color(0xFFFBBC05),
          Color(0xFFEA4335),
          Color(0xFF4285F4),
        ],
      ).createShader(bounds),
      child: const Text(
        'G',
        style: TextStyle(
          color: Colors.white,
          fontSize: 20,
          height: 1,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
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
