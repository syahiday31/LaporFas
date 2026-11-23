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

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          for (var index = 0; index < options.length; index++) ...[
            if (index > 0) const SizedBox(width: 8),
            _FilterChip(
              label: options[index].label,
              selected: selected == options[index].value,
              onTap: () => onSelected(options[index].value),
            ),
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
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Container(
            height: 36,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: selected ? WargaColors.primary : WargaColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: selected
                  ? null
                  : Border.all(color: WargaColors.divider, width: 1),
            ),
            child: Text(
              label,
              style: WargaTextStyles.body.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: selected ? Colors.white : WargaColors.textDark,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
