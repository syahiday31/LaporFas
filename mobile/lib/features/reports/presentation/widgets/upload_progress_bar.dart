import 'package:flutter/material.dart';

import '../../../../app/theme/warga_colors.dart';
import '../../../../app/theme/warga_text_styles.dart';

class UploadProgressBar extends StatelessWidget {
  const UploadProgressBar({
    super.key,
    required this.current,
    required this.total,
    required this.value,
  });

  final int current;
  final int total;
  final double value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Mengunggah foto $current dari $total',
          style: WargaTextStyles.caption,
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: LinearProgressIndicator(
            minHeight: 6,
            value: value.clamp(0.0, 1.0),
            color: WargaColors.primary,
            backgroundColor: WargaColors.surfaceMuted,
          ),
        ),
      ],
    );
  }
}
