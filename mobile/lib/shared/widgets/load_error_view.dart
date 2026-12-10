import 'package:flutter/material.dart';

import '../../app/theme/warga_colors.dart';
import '../../app/theme/warga_text_styles.dart';
import 'warga_buttons.dart';

class LoadErrorView extends StatelessWidget {
  const LoadErrorView({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.cloud_off_rounded,
            size: 56,
            color: WargaColors.textDark.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              message,
              style: WargaTextStyles.body,
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: 200,
            child: WargaPrimaryButton(label: 'Coba Lagi', onPressed: onRetry),
          ),
        ],
      ),
    );
  }
}
