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

  @override
  Widget build(BuildContext context) {
    final options = <({String label, ReportStatus? value})>[
      (label: 'Semua', value: null),
      (label: 'Menunggu Verifikasi', value: ReportStatus.menungguVerifikasi),
      (label: 'Sedang Dikerjakan', value: ReportStatus.diproses),
      (label: 'Selesai', value: ReportStatus.selesai),
      (label: 'Ditolak', value: ReportStatus.ditolak),
    ];

    // Scroll horizontal agar chip tampil compact satu baris sesuai desain target
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final option in options) ...[
            _FilterChip(
              label: option.label,
              selected: selected == option.value,
              onTap: () => onSelected(option.value),
            ),
            const SizedBox(width: 8),
          ],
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
                : Border.all(color: WargaColors.divider, width: 1),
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
