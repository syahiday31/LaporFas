import 'package:flutter/material.dart';

import '../../app/theme/warga_colors.dart';
import '../../app/theme/warga_text_styles.dart';
import 'warga_buttons.dart';

Future<bool> showWargaDialog(
  BuildContext context, {
  String? title,
  required String message,
  required String primaryLabel,
  String? secondaryLabel,
}) async {
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: WargaColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: title == null
          ? null
          : Text(
              title,
              style: WargaTextStyles.bodyStrong.copyWith(fontSize: 16),
            ),
      content: Text(message, style: WargaTextStyles.body),
      actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      actions: [
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            WargaPrimaryButton(
              label: primaryLabel,
              onPressed: () => Navigator.pop(dialogContext, true),
            ),
            if (secondaryLabel != null) ...[
              const SizedBox(height: 8),
              WargaSecondaryButton(
                label: secondaryLabel,
                onPressed: () => Navigator.pop(dialogContext, false),
              ),
            ],
          ],
        ),
      ],
    ),
  );
  return result ?? false;
}
