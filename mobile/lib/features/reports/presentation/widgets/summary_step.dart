import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../app/theme/warga_colors.dart';
import '../../../../app/theme/warga_text_styles.dart';
import '../../domain/entities/submit_result.dart';
import '../providers/create_report_controller.dart';
import 'location_mini_map.dart';
import 'report_category_icons.dart';
import 'summary_section_card.dart';

typedef SummaryMiniMapBuilder = Widget Function(
  double latitude,
  double longitude,
);

class SummaryStep extends StatelessWidget {
  const SummaryStep({super.key, required this.controller, this.miniMapBuilder});

  final CreateReportController controller;
  final SummaryMiniMapBuilder? miniMapBuilder;

  @override
  Widget build(BuildContext context) {
    final categoryIssue = controller.issueFor(ReportSection.category);
    final photoIssue = controller.issueFor(ReportSection.photos);
    final locationIssue = controller.issueFor(ReportSection.location);
    final descriptionIssue = controller.issueFor(ReportSection.description);
    final location = controller.location;
    final canEdit = !controller.isSubmitting;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      children: [
        Text(
          'Periksa Laporanmu',
          style: WargaTextStyles.screenTitle.copyWith(fontSize: 24),
        ),
        const SizedBox(height: 16),
        SummarySectionCard(
          title: 'Kategori',
          issue: categoryIssue,
          onEdit: canEdit
              ? () => controller.editSection(ReportSection.category)
              : null,
          child: controller.selectedCategory == null
              ? const SizedBox.shrink()
              : Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: WargaColors.primary.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Builder(
                        builder: (_) {
                          final name = controller.selectedCategory!.name;
                          final asset = categoryAssetForCategory(name);
                          if (asset == null) {
                            return Icon(
                              iconForCategory(name),
                              color: WargaColors.primaryDark,
                            );
                          }
                          // SVG (mis. lampu_jalan_mati.svg) harus pakai SvgPicture
                          if (asset.endsWith('.svg')) {
                            return SvgPicture.asset(
                              asset,
                              fit: BoxFit.contain,
                            );
                          }
                          return Image.asset(
                            asset,
                            fit: BoxFit.contain,
                            errorBuilder: (_, _, _) => Icon(
                              iconForCategory(name),
                              color: WargaColors.primaryDark,
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        controller.selectedCategory!.name,
                        style: WargaTextStyles.bodyStrong,
                      ),
                    ),
                  ],
                ),
        ),
        const SizedBox(height: 12),
        SummarySectionCard(
          title: 'Foto',
          issue: photoIssue,
          onEdit: canEdit
              ? () => controller.editSection(ReportSection.photos)
              : null,
          child: controller.photoPaths.isEmpty
              ? const SizedBox.shrink()
              : Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final path in controller.photoPaths)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.file(
                          File(path),
                          width: 64,
                          height: 64,
                          fit: BoxFit.cover,
                          cacheWidth: 128,
                          cacheHeight: 128,
                          errorBuilder: (_, _, _) => Container(
                            width: 64,
                            height: 64,
                            color: WargaColors.surfaceMuted,
                          ),
                        ),
                      ),
                  ],
                ),
        ),
        const SizedBox(height: 12),
        SummarySectionCard(
          title: 'Lokasi',
          issue: locationIssue,
          onEdit: canEdit
              ? () => controller.editSection(ReportSection.location)
              : null,
          child: location == null
              ? const SizedBox.shrink()
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    miniMapBuilder?.call(
                          location.latitude,
                          location.longitude,
                        ) ??
                        LocationMiniMap(
                          latitude: location.latitude,
                          longitude: location.longitude,
                          height: 100,
                        ),
                    const SizedBox(height: 8),
                    Text(
                      location.address ??
                          '${location.latitude.toStringAsFixed(4)}, ${location.longitude.toStringAsFixed(4)}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: WargaTextStyles.caption,
                    ),
                  ],
                ),
        ),
        const SizedBox(height: 12),
        SummarySectionCard(
          title: 'Deskripsi',
          issue: descriptionIssue,
          onEdit: canEdit
              ? () => controller.editSection(ReportSection.description)
              : null,
          child: Text(controller.description, style: WargaTextStyles.body),
        ),
      ],
    );
  }
}
