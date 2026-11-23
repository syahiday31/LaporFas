import 'package:flutter/material.dart';

import '../../../../app/theme/warga_colors.dart';
import '../../../../app/theme/warga_text_styles.dart';
import '../../domain/report_messages.dart';

class LocationUnavailableBanner extends StatelessWidget {
  const LocationUnavailableBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF3D1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: WargaColors.accent),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.warning_amber_rounded, color: WargaColors.accent),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                ReportMessages.locationUnavailable,
                style: WargaTextStyles.body.copyWith(fontSize: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
