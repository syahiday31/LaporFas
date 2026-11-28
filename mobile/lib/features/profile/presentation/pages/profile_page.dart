import 'package:flutter/material.dart';

import '../../../../app/theme/warga_colors.dart';
import '../../../../app/theme/warga_text_styles.dart';
import '../../../../shared/widgets/warga_buttons.dart';
import '../../../auth/domain/entities/auth_user.dart';
import 'edit_profile_page.dart';
import '../widgets/profile_header.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key, required this.user, required this.onLogout});

  final AuthUser user;
  final Future<void> Function() onLogout;

  @override
  Widget build(BuildContext context) {
    final safeTop = MediaQuery.paddingOf(context).top;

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
              user.fullName,
              textAlign: TextAlign.center,
              style: WargaTextStyles.screenTitle.copyWith(fontSize: 22),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFFEAF1FC),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'Warga',
                style: WargaTextStyles.body.copyWith(
                  color: WargaColors.primaryDark,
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
                    value: user.fullName,
                  ),
                  const Divider(height: 1, color: WargaColors.divider),
                  _ProfileDetail(
                    icon: Icons.email_outlined,
                    label: 'Email',
                    value: user.email,
                  ),
                  const Divider(height: 1, color: WargaColors.divider),
                  _ProfileDetail(
                    icon: Icons.phone_outlined,
                    label: 'Nomor Telepon',
                    value: user.phone,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
              child: WargaPrimaryButton(
                label: 'Edit Profil',
                icon: Icons.edit_outlined,
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => EditProfilePage(user: user),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
              child: WargaSecondaryButton(
                label: 'Keluar',
                icon: Icons.logout_rounded,
                onPressed: () async => onLogout(),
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
