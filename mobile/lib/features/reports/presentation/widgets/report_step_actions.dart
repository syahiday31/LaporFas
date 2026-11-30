import 'package:flutter/material.dart';

import '../../../../app/theme/warga_colors.dart';
import '../../../../shared/widgets/warga_buttons.dart';

class ReportStepActions extends StatelessWidget {
  const ReportStepActions({
    super.key,
    required this.onBack,
    required this.onNext,
    this.nextLabel = 'Lanjut',
    this.nextLoading = false,
    this.nextLoadingLabel,
    this.backEnabled = true,
    this.top,
  });

  final VoidCallback onBack;
  final VoidCallback? onNext;
  final String nextLabel;
  final bool nextLoading;
  final String? nextLoadingLabel;
  final bool backEnabled;
  final Widget? top;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Container(
      decoration: const BoxDecoration(
        color: WargaColors.surface,
        border: Border(top: BorderSide(color: WargaColors.divider, width: 1)),
      ),
      padding: EdgeInsets.fromLTRB(20, 12, 20, 12 + bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (top != null) ...[top!, const SizedBox(height: 8)],
          Row(
            children: [
              Expanded(
                child: WargaSecondaryButton(
                  label: 'Kembali',
                  onPressed: backEnabled ? onBack : null,
                  borderRadius: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: WargaPrimaryButton(
                  label: nextLabel,
                  onPressed: onNext,
                  loading: nextLoading,
                  loadingLabel: nextLoadingLabel,
                  borderRadius: 24,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
