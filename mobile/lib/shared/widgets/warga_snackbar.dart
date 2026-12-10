import 'package:flutter/material.dart';

import '../../app/theme/warga_colors.dart';
import '../../app/theme/warga_text_styles.dart';

enum WargaSnackBarKind { error, info }

void showWargaSnackBar(
  BuildContext context,
  String message, {
  WargaSnackBarKind kind = WargaSnackBarKind.error,
}) {
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      content: Text(
        message,
        style: WargaTextStyles.body.copyWith(color: Colors.white),
      ),
      backgroundColor: kind == WargaSnackBarKind.error
          ? WargaColors.error
          : WargaColors.primaryDark,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      behavior: SnackBarBehavior.floating,
      duration: const Duration(seconds: 4),
    ),
  );
}
