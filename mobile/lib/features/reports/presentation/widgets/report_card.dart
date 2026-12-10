import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/warga_colors.dart';
import '../../../../app/theme/warga_text_styles.dart';
import '../../../../shared/widgets/status_chip.dart';
import '../../domain/entities/report.dart';
import 'report_category_icons.dart';
import 'report_media_url.dart';

class ReportCard extends StatelessWidget {
  const ReportCard({super.key, required this.report, required this.onTap});

  final Report report;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final address = report.address?.trim();
    final displayAddress = address == null || address.isEmpty
        ? '${report.latitude.toStringAsFixed(5)}, ${report.longitude.toStringAsFixed(5)}'
        : address;
    final date = DateFormat('dd MMM yyyy', 'id_ID').format(report.createdAt);

    return Semantics(
      label:
          '${report.category.name}, $displayAddress, status ${report.status.label}',
      button: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 96),
        decoration: BoxDecoration(
          color: WargaColors.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
              color: Color(0x14000000),
              blurRadius: 12,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _Photo(
                  url: report.thumbnailUrl,
                  categoryName: report.category.name,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        report.category.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: WargaTextStyles.body.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: WargaColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        displayAddress,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: WargaTextStyles.caption,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              date,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: WargaTextStyles.caption.copyWith(
                                color: WargaColors.textDark.withValues(
                                  alpha: 0.6,
                                ),
                              ),
                            ),
                          ),
                          StatusChip(
                            status: report.status,
                            size: StatusChipSize.small,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Photo extends StatelessWidget {
  const _Photo({required this.url, required this.categoryName});

  final String? url;
  final String categoryName;

  @override
  Widget build(BuildContext context) {
    if (url == null || url!.trim().isEmpty) return _fallback();

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: 64,
        height: 64,
        child: Image.network(
          resolveReportMediaUrl(url!),
          fit: BoxFit.cover,
          cacheWidth: 128,
          cacheHeight: 128,
          errorBuilder: (_, _, _) => _fallback(),
          loadingBuilder: (_, child, progress) {
            if (progress == null) return child;
            return _fallback();
          },
        ),
      ),
    );
  }

  Widget _fallback() {
    // Tampilkan ilustrasi kategori (atau titik tiga untuk Lainnya) saat foto tidak tersedia.
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        color: WargaColors.surfaceMuted,
        borderRadius: BorderRadius.circular(12),
      ),
      alignment: Alignment.center,
      child: CategoryIconVisual(
        categoryName: categoryName,
        size: 48,
        iconSize: 34,
      ),
    );
  }
}
