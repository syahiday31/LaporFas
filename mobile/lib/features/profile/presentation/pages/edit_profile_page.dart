import 'package:flutter/material.dart';

import '../../../../app/theme/warga_colors.dart';
import '../../../../app/theme/warga_text_styles.dart';
import '../../../../core/errors/api_exception.dart';
import '../../../../core/network/api_client.dart';
import '../../../auth/domain/entities/auth_user.dart';
import '../../../../shared/widgets/warga_buttons.dart';
import '../widgets/profile_header.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({
    super.key,
    required this.user,
    required this.apiClient,
  });

  final AuthUser user;
  final ApiClient apiClient;

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController = TextEditingController(
    text: widget.user.fullName,
  );
  late final TextEditingController _emailController = TextEditingController(
    text: widget.user.email,
  );
  late final TextEditingController _phoneController = TextEditingController(
    text: widget.user.phone,
  );
  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_isSaving || !(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isSaving = true);
    try {
      final response = await widget.apiClient.put('profile', {
        'full_name': _nameController.text.trim(),
        'email': _emailController.text.trim(),
        'phone': _phoneController.text.trim(),
      });
      final updatedUser = AuthUser.fromApiResponse(response);
      if (!mounted) return;
      Navigator.of(context).pop(updatedUser);
    } on ApiException catch (error) {
      _showError(error.message);
    } on Exception catch (error) {
      _showError('Gagal menyimpan profil: $error');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final safeTop = MediaQuery.paddingOf(context).top;

    return Scaffold(
      backgroundColor: WargaColors.background,
      body: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(
              height: safeTop + 218,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.topCenter,
                children: [
                  ProfileHeader(
                    safeTop: safeTop,
                    showWordmark: false,
                    onBack: () => Navigator.of(context).pop(),
                  ),
                  Positioned(
                    top: safeTop + 106,
                    child: const ProfileAvatar(editable: true),
                  ),
                ],
              ),
            ),
            Form(
              key: _formKey,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _ProfileInput(
                      label: 'Nama Pengguna',
                      icon: Icons.person_rounded,
                      controller: _nameController,
                      textCapitalization: TextCapitalization.words,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Nama wajib diisi.';
                        }
                        if (value.trim().length > 255) {
                          return 'Nama maksimal 255 karakter.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    _ProfileInput(
                      label: 'Email',
                      icon: Icons.email_rounded,
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) {
                        final email = value?.trim() ?? '';
                        if (email.isEmpty) return 'Email wajib diisi.';
                        if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                            .hasMatch(email)) {
                          return 'Format email tidak valid.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    _ProfileInput(
                      label: 'Nomor Telepon',
                      icon: Icons.phone_rounded,
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Nomor telepon wajib diisi.';
                        }
                        if (value.trim().length > 20) {
                          return 'Nomor telepon maksimal 20 karakter.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: WargaSecondaryButton(
                            label: 'Batal',
                            onPressed: _isSaving
                                ? null
                                : () => Navigator.of(context).pop(),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: WargaPrimaryButton(
                            label: 'Simpan',
                            loadingLabel: 'Menyimpan',
                            loading: _isSaving,
                            onPressed: _save,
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
      ),
    );
  }
}

class _ProfileInput extends StatelessWidget {
  const _ProfileInput({
    required this.label,
    required this.icon,
    required this.controller,
    this.validator,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
  });

  final String label;
  final IconData icon;
  final TextEditingController controller;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: WargaTextStyles.bodyStrong.copyWith(fontSize: 13)),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          textCapitalization: textCapitalization,
          validator: validator,
          style: WargaTextStyles.body,
          decoration: InputDecoration(
            prefixIcon: Icon(icon, size: 20, color: WargaColors.textDark),
            filled: true,
            fillColor: WargaColors.surface,
            contentPadding: const EdgeInsets.symmetric(vertical: 14),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFF8DAFFF)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(
                color: WargaColors.primary,
                width: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
