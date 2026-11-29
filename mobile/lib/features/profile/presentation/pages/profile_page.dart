import 'package:flutter/material.dart';

import '../../../../app/theme/warga_colors.dart';
import '../../../../app/theme/warga_text_styles.dart';
import '../../../../core/network/api_client.dart';
import '../../../../shared/widgets/warga_buttons.dart';
import '../../../auth/domain/entities/auth_user.dart';
import 'edit_profile_page.dart';
import '../widgets/profile_header.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({
    super.key,
    required this.user,
    required this.apiClient,
    required this.onProfileUpdated,
    required this.onLogout,
  });

  final AuthUser user;
  final ApiClient apiClient;
  final void Function(AuthUser user) onProfileUpdated;
  final Future<void> Function() onLogout;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late AuthUser _user = widget.user;

  Future<void> _editProfile() async {
    final updatedUser = await Navigator.of(context).push<AuthUser>(
      MaterialPageRoute<AuthUser>(
        builder: (_) =>
            EditProfilePage(user: _user, apiClient: widget.apiClient),
      ),
    );
    if (!mounted || updatedUser == null) return;

    setState(() => _user = updatedUser);
    widget.onProfileUpdated(updatedUser);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profil berhasil diperbarui.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final safeTop = MediaQuery.paddingOf(context).top;
    final isAdmin = _user.role.toLowerCase() == 'admin';

    return Container(
      color: WargaColors.background,
      child: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(
              height: safeTop + 185,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.topCenter,
                children: [
                  ProfileHeader(safeTop: safeTop),
                  Positioned(top: safeTop + 98, child: const ProfileAvatar()),
                ],
              ),
            ),
            Text(
              _user.fullName,
              textAlign: TextAlign.center,
              style: WargaTextStyles.screenTitle.copyWith(fontSize: 22),
            ),
            const SizedBox(height: 8),
            Container(
              key: const ValueKey('profile-role-badge'),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
              decoration: BoxDecoration(
                color: isAdmin
                    ? WargaColors.statusRejectedBg
                    : const Color(0xFFEAF1FC),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                isAdmin ? 'Admin' : 'Warga',
                style: WargaTextStyles.body.copyWith(
                  color: isAdmin
                      ? WargaColors.statusRejectedFg
                      : WargaColors.primaryDark,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 22),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              decoration: BoxDecoration(
                color: WargaColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: WargaColors.divider),
              ),
              child: Column(
                children: [
                  _ProfileDetail(
                    icon: Icons.person_outline_rounded,
                    label: 'Nama Lengkap',
                    value: _user.fullName,
                  ),
                  const Divider(height: 1, color: WargaColors.divider),
                  _ProfileDetail(
                    icon: Icons.email_outlined,
                    label: 'Email',
                    value: _user.email,
                  ),
                  const Divider(height: 1, color: WargaColors.divider),
                  _ProfileDetail(
                    icon: Icons.phone_outlined,
                    label: 'Nomor Telepon',
                    value: _user.phone,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
              child: WargaPrimaryButton(
                label: 'Edit Profil',
                icon: Icons.edit_outlined,
                onPressed: _editProfile,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
              child: WargaSecondaryButton(
                label: 'Keluar',
                icon: Icons.logout_rounded,
                onPressed: () async => widget.onLogout(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileDetail extends StatelessWidget {
  const _ProfileDetail({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 13),
      child: Row(
        children: [
          Icon(icon, size: 20, color: WargaColors.primary),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: WargaTextStyles.caption.copyWith(
                    color: WargaColors.textDark.withValues(alpha: 0.7),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value.isEmpty ? '-' : value,
                  style: WargaTextStyles.bodyStrong,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
