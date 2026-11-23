import 'package:flutter/material.dart';

import '../../../../app/theme/warga_colors.dart';
import '../../../../app/theme/warga_text_styles.dart';
import '../../../../shared/widgets/city_wave.dart';
import '../../../../shared/widgets/status_chip.dart';
import '../../../../shared/widgets/warga_buttons.dart';
import '../../domain/entities/report.dart';
import '../widgets/success_illustration.dart';

typedef ViewReportDetail = void Function(BuildContext context, Report report);

class ReportSuccessPage extends StatelessWidget {
  const ReportSuccessPage({
    super.key,
    required this.report,
    required this.onViewDetail,
  });

  final Report report;
  final ViewReportDetail onViewDetail;

  void _backToReports(BuildContext context) {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _backToReports(context);
      },
      child: Scaffold(
        backgroundColor: WargaColors.background,
        body: SafeArea(
          child: Column(
            children: [
              const Spacer(),
              const SuccessIllustration(),
              const CityWave(height: 120),
              const SizedBox(height: 12),
              Semantics(
                header: true,
                liveRegion: true,
                child: Text(
                  'Laporan Terkirim!',
                  style: WargaTextStyles.screenTitle.copyWith(fontSize: 24),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Text(
                  'Laporanmu sedang menunggu verifikasi petugas.',
                  style: WargaTextStyles.body,
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 20),
              StatusChip(status: report.status, size: StatusChipSize.large),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: WargaPrimaryButton(
                  label: 'Lihat Detail Laporan',
                  onPressed: () => onViewDetail(context, report),
                ),
              ),
              TextButton(
                onPressed: () => _backToReports(context),
                style: TextButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                child: Text(
                  'Kembali ke Laporan Saya',
                  style: WargaTextStyles.link,
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
