import 'package:flutter/material.dart';

import '../../../../app/theme/warga_colors.dart';
import '../../../../app/theme/warga_text_styles.dart';
import '../../../../shared/widgets/warga_buttons.dart';

class RejectionNoticeBox extends StatelessWidget {
  const RejectionNoticeBox({
    super.key,
    required this.reason,
    required this.onCreateReport,
  });

  final String? reason;
  final VoidCallback onCreateReport;

  @override
  Widget build(BuildContext context) {
    final hasReason = reason != null && reason!.trim().isNotEmpty;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: WargaColors.statusRejectedBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: WargaColors.error),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Laporan Ditolak',
            style: WargaTextStyles.bodyStrong.copyWith(
              fontSize: 14,
              color: WargaColors.error,
            ),
          ),
          if (hasReason) ...[
            const SizedBox(height: 4),
            Text(reason!, style: WargaTextStyles.body.copyWith(fontSize: 14)),
          ],
          const SizedBox(height: 12),
          WargaPrimaryButton(
            label: 'Buat Laporan Baru',
            onPressed: onCreateReport,
          ),
        ],
      ),
    );
  }
}
