import 'package:flutter/material.dart';

import '../../../../app/theme/warga_colors.dart';
import '../../../../app/theme/warga_text_styles.dart';
import '../../domain/entities/report.dart';
import 'report_media_url.dart';

class CompletionResultBox extends StatelessWidget {
  const CompletionResultBox({
    super.key,
    required this.note,
    required this.photos,
  });

  final String? note;
  final List<ReportPhoto> photos;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: WargaColors.statusDoneBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: WargaColors.statusDoneFg),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (photos.isNotEmpty) ...[
            SizedBox(
              width: 88,
              height: 88,
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      resolveReportMediaUrl(photos.first.url),
                      width: 88,
                      height: 88,
                      fit: BoxFit.cover,
                      cacheWidth: 176,
                      cacheHeight: 176,
                      errorBuilder: (_, _, _) => Container(
                        width: 88,
                        height: 88,
                        color: WargaColors.surfaceMuted,
                        child: Icon(
                          Icons.image_outlined,
                          color: WargaColors.textDark.withValues(alpha: 0.4),
                        ),
                      ),
                    ),
                  ),
                  if (photos.length > 1)
                    Positioned(
                      right: 4,
                      bottom: 4,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: WargaColors.statusDoneFg,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '+${photos.length - 1}',
                          style: WargaTextStyles.caption.copyWith(
                            color: Colors.white,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hasil Penanganan',
                  style: WargaTextStyles.bodyStrong.copyWith(
                    fontSize: 14,
                    color: WargaColors.statusDoneFg,
                  ),
                ),
                if (note != null && note!.trim().isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    note!,
                    style: WargaTextStyles.body.copyWith(fontSize: 14),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
