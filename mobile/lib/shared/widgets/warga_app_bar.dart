import 'package:flutter/material.dart';

import '../../app/theme/warga_colors.dart';
import '../../app/theme/warga_text_styles.dart';

/// AppBar khusus Modul Warga: putih, flat, garis bawah tipis.
class WargaAppBar extends StatelessWidget implements PreferredSizeWidget {
  const WargaAppBar({
    super.key,
    required this.title,
    this.onBack,
    this.showBack = true,
    this.actions,
    this.leadingIcon = Icons.arrow_back_rounded,
    this.leadingTooltip = 'Kembali',
  });

  final String title;
  final VoidCallback? onBack;
  final bool showBack;
  final List<Widget>? actions;
  final IconData leadingIcon;
  final String leadingTooltip;

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      toolbarHeight: 56,
      backgroundColor: WargaColors.surface,
      elevation: 0,
      scrolledUnderElevation: 0,
      leading: showBack
          ? IconButton(
              icon: Icon(leadingIcon),
              color: WargaColors.primaryDark,
              tooltip: leadingTooltip,
              onPressed: onBack ?? () => Navigator.maybePop(context),
            )
          : null,
      automaticallyImplyLeading: false,
      title: Text(title, style: WargaTextStyles.screenTitle),
      titleSpacing: showBack ? 0 : 16,
      centerTitle: false,
      actions: actions,
      bottom: const PreferredSize(
        preferredSize: Size.fromHeight(1),
        child: Divider(height: 1, thickness: 1, color: WargaColors.divider),
      ),
    );
  }
}
