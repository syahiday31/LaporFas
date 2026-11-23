import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../app/theme/warga_colors.dart';
import '../../app/theme/warga_text_styles.dart';
import '../../features/reports/domain/entities/report_status.dart';

/// Ukuran chip status.
enum StatusChipSize {
  /// Ukuran kecil (28 dp) untuk kartu daftar.
  small,

  /// Ukuran besar (40 dp) untuk halaman detail.
  large,
}

/// Chip pil menampilkan status laporan dengan ikon & teks.
class StatusChip extends StatelessWidget {
  const StatusChip({
    super.key,
    required this.status,
    this.size = StatusChipSize.small,
  });

  final ReportStatus status;
  final StatusChipSize size;

  @override
  Widget build(BuildContext context) {
    final isSmall = size == StatusChipSize.small;
    final height = isSmall ? 28.0 : 40.0;
    final hPadding = isSmall ? 12.0 : 16.0;
    final iconSize = isSmall ? 16.0 : 20.0;

    final (bg, fg, icon) = _statusStyle(status);

    final textStyle = isSmall
        ? WargaTextStyles.chipLabel.copyWith(color: fg)
        : GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: fg,
          );

    return Semantics(
      label: 'Status laporan: ${status.label}',
      child: Container(
        height: height,
        padding: EdgeInsets.symmetric(horizontal: hPadding),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(height / 2),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: iconSize, color: fg),
            const SizedBox(width: 6),
            Text(status.label, style: textStyle),
          ],
        ),
      ),
    );
  }

  /// Warna latar, warna teks/ikon, dan ikon per status.
  static (Color, Color, IconData) _statusStyle(ReportStatus status) {
    return switch (status) {
      ReportStatus.menungguVerifikasi => (
        WargaColors.statusPendingBg,
        WargaColors.statusPendingFg,
        Icons.schedule_rounded,
      ),
      ReportStatus.diproses => (
        WargaColors.statusProgressBg,
        WargaColors.statusProgressFg,
        Icons.build_rounded,
      ),
      ReportStatus.ditolak => (
        WargaColors.statusRejectedBg,
        WargaColors.statusRejectedFg,
        Icons.cancel_outlined,
      ),
      ReportStatus.selesai => (
        WargaColors.statusDoneBg,
        WargaColors.statusDoneFg,
        Icons.check_circle_outline_rounded,
      ),
    };
  }
}
