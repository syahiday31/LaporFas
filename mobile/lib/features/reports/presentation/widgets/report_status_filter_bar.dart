import 'package:flutter/material.dart';

import '../../../../app/theme/warga_colors.dart';
import '../../../../app/theme/warga_text_styles.dart';
import '../../domain/entities/report_status.dart';

class ReportStatusFilterBar extends StatelessWidget {
  const ReportStatusFilterBar({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final ReportStatus? selected;
  final ValueChanged<ReportStatus?> onSelected;

  Widget _buildChip(String label, ReportStatus? value) {
    return _FilterChip(
      label: label,
      selected: selected == value,
      onTap: () => onSelected(value),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Susunan tetap 2 chip di baris atas dan 3 chip di baris bawah tanpa scroll.
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildChip('Semua', null),
                const SizedBox(width: 8),
                _buildChip(
                  'Menunggu Verifikasi',
                  ReportStatus.menungguVerifikasi,
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildChip('Sedang Dikerjakan', ReportStatus.diproses),
                const SizedBox(width: 8),
                _buildChip('Selesai', ReportStatus.selesai),
                const SizedBox(width: 8),
                _buildChip('Ditolak', ReportStatus.ditolak),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      label: label,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          height: 34,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: selected ? WargaColors.primary : WargaColors.surface,
            borderRadius: BorderRadius.circular(17),
            border: selected
                ? null
                : Border.all(color: const Color(0xFFD5DCEB), width: 1),
          ),
          child: Center(
            child: Text(
              label,
              style: WargaTextStyles.body.copyWith(
                fontSize: 13,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                color: selected ? Colors.white : WargaColors.textDark,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
