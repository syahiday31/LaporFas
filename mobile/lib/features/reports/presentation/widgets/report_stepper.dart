import 'package:flutter/material.dart';

import '../../../../app/theme/warga_colors.dart';
import '../../../../app/theme/warga_text_styles.dart';

class ReportStepper extends StatelessWidget {
  const ReportStepper({super.key, required this.currentStep});

  final int currentStep;

  static const labels = ['Kategori', 'Foto', 'Lokasi', 'Deskripsi'];

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      decoration: const BoxDecoration(
        color: WargaColors.surface,
        border: Border(
          bottom: BorderSide(color: WargaColors.divider, width: 1),
        ),
      ),
      child: LayoutBuilder(
        builder: (context, _) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var index = 0; index < labels.length; index++) ...[
                if (index > 0)
                  Expanded(
                    child: Container(
                      height: 2,
                      margin: const EdgeInsets.only(top: 15),
                      color: index <= currentStep
                          ? WargaColors.primary
                          : const Color(0xFFD5DCEB),
                    ),
                  ),
                SizededStep(
                  index: index,
                  label: labels[index],
                  currentStep: currentStep,
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class SizededStep extends StatelessWidget {
  const SizededStep({
    super.key,
    required this.index,
    required this.label,
    required this.currentStep,
  });

  final int index;
  final String label;
  final int currentStep;

  @override
  Widget build(BuildContext context) {
    final done = index < currentStep;
    final active = index == currentStep;
    final state = done
        ? 'selesai'
        : active
        ? 'sedang aktif'
        : 'belum';
    return Semantics(
      label: 'Langkah ${index + 1} dari 4: $label, $state',
      child: SizedBox(
        width: 72,
        child: Column(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: done
                    ? WargaColors.primary
                    : active
                    ? WargaColors.primaryDark
                    : const Color(0xFFE6EBF5),
              ),
              alignment: Alignment.center,
              child: done
                  ? const Icon(
                      Icons.check_rounded,
                      size: 18,
                      color: Colors.white,
                    )
                  : Text(
                      '${index + 1}',
                      style: WargaTextStyles.body.copyWith(
                        fontSize: 14,
                        fontWeight: active ? FontWeight.w700 : FontWeight.w400,
                        color: active
                            ? Colors.white
                            : WargaColors.textDark.withValues(alpha: 0.6),
                      ),
                    ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              style: WargaTextStyles.caption.copyWith(
                fontWeight: active ? FontWeight.w700 : FontWeight.w400,
                color: active
                    ? WargaColors.primaryDark
                    : WargaColors.textDark.withValues(alpha: done ? 1 : 0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
