import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/warga_colors.dart';
import '../../../../app/theme/warga_text_styles.dart';
import '../../../../shared/widgets/load_error_view.dart';
import '../../../../shared/widgets/status_chip.dart';
import '../../../../shared/widgets/warga_app_bar.dart';
import '../../../../shared/widgets/warga_snackbar.dart';
import '../../reports_dependencies.dart';
import '../../domain/entities/report.dart';
import '../../domain/entities/report_status.dart';
import '../providers/report_detail_controller.dart';
import '../widgets/completion_result_box.dart';
import '../widgets/location_mini_map.dart';
import '../widgets/progress_timeline.dart';
import '../widgets/rejection_notice_box.dart';
import '../widgets/report_detail_skeleton.dart';
import '../widgets/report_photo_gallery.dart';

typedef DetailMiniMapBuilder = Widget Function(
  double latitude,
  double longitude,
);

class ReportDetailPage extends StatefulWidget {
  const ReportDetailPage({
    super.key,
    required this.deps,
    required this.report,
    required this.onCreateReport,
    this.miniMapBuilder,
  });

  final ReportsDependencies deps;
  final Report report;
  final VoidCallback onCreateReport;
  final DetailMiniMapBuilder? miniMapBuilder;

  @override
  State<ReportDetailPage> createState() => _ReportDetailPageState();
}

class _ReportDetailPageState extends State<ReportDetailPage> {
  late final ReportDetailController _controller = ReportDetailController(
    repository: widget.deps.reports,
    reportId: widget.report.id,
    initial: widget.report,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_controller.status == ReportDetailStatus.loaded) {
        _controller.refresh();
      } else {
        _controller.load();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    final message = await _controller.refresh();
    if (!mounted || message == null) return;
    showWargaSnackBar(context, message);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: WargaColors.background,
      appBar: const WargaAppBar(
        title: 'Detail Laporan',
        leadingIcon: Icons.close_rounded,
        leadingTooltip: 'Tutup',
      ),
      body: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
          return RefreshIndicator(
            color: WargaColors.primary,
            onRefresh: _refresh,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: _buildContent(),
            ),
          );
        },
      ),
    );
  }

  Widget _buildContent() {
    switch (_controller.status) {
      case ReportDetailStatus.loading:
        return const ReportDetailSkeleton();
      case ReportDetailStatus.error:
        return SizedBox(
          height: MediaQuery.sizeOf(context).height - 56,
          child: LoadErrorView(
            message: _controller.errorMessage,
            onRetry: _controller.load,
          ),
        );
      case ReportDetailStatus.loaded:
        final report = _controller.report!;
        final address = report.address?.trim();
        final displayAddress = address == null || address.isEmpty
            ? '${report.latitude.toStringAsFixed(4)}, ${report.longitude.toStringAsFixed(4)}'
            : address;
        final updated = DateFormat(
          'd MMMM yyyy, HH.mm',
          'id_ID',
        ).format(report.updatedAt);
        final created = DateFormat(
          'd MMM yyyy',
          'id_ID',
        ).format(report.createdAt);

        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              StatusChip(status: report.status, size: StatusChipSize.large),
              const SizedBox(height: 8),
              Text('Diperbarui $updated', style: WargaTextStyles.caption),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ReportPhotoGallery(
                      photos: report.photos,
                      fallbackCategoryName: report.category.name,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            report.category.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: WargaTextStyles.bodyStrong.copyWith(
                              fontSize: 18,
                            ),
                          ),
                        ),
                        Text(created, style: WargaTextStyles.caption),
                      ],
                    ),
                    const SizedBox(height: 12),
                    widget.miniMapBuilder?.call(
                          report.latitude,
                          report.longitude,
                        ) ??
                        LocationMiniMap(
                          latitude: report.latitude,
                          longitude: report.longitude,
                          height: 140,
                        ),
                    const SizedBox(height: 8),
                    Text(displayAddress, style: WargaTextStyles.body),
                    const SizedBox(height: 12),
                    // Deskripsi hanya tampil saat laporan belum selesai/ditolak
                    if (report.status == ReportStatus.menungguVerifikasi ||
                        report.status == ReportStatus.diproses) ...[
                      Text(report.description, style: WargaTextStyles.body),
                      const SizedBox(height: 12),
                    ],
                    if (report.status == ReportStatus.selesai) ...[
                      CompletionResultBox(
                        note: _controller.completionNote,
                        photos: _controller.completionPhotos,
                      ),
                      const SizedBox(height: 12),
                    ],
                    if (report.status == ReportStatus.ditolak) ...[
                      RejectionNoticeBox(
                        reason: _controller.rejectionReason,
                        onCreateReport: widget.onCreateReport,
                      ),
                      const SizedBox(height: 12),
                    ],
                    const SizedBox(height: 12),
                    Text(
                      'Progress Laporan',
                      style: WargaTextStyles.bodyStrong.copyWith(
                        fontSize: 18,
                        color: WargaColors.primaryDark,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ProgressTimeline(steps: _controller.timeline),
                  ],
                ),
              ),
            ],
          ),
        );
    }
  }
}
