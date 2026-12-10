import 'package:flutter/material.dart';

import '../../../../app/theme/warga_colors.dart';
import '../../../../app/theme/warga_text_styles.dart';
import '../../../../shared/widgets/warga_buttons.dart';

class MyReportsEmptyState extends StatelessWidget {
  const MyReportsEmptyState({super.key, required this.onCreateReport});

  final VoidCallback onCreateReport;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.location_on_rounded,
                size: 120,
                color: WargaColors.primary,
              ),
              const SizedBox(height: 12),
              Text(
                'Belum ada laporan',
                style: WargaTextStyles.screenTitle.copyWith(fontSize: 24),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Laporkan kerusakan fasilitas di sekitarmu',
                style: WargaTextStyles.caption,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 28),
              WargaPrimaryButton(
                label: 'Buat Laporan',
                onPressed: onCreateReport,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
