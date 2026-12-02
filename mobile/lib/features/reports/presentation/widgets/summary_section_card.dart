import 'package:flutter/material.dart';

import '../../../../app/theme/warga_colors.dart';
import '../../../../app/theme/warga_text_styles.dart';

class SummarySectionCard extends StatelessWidget {
  const SummarySectionCard({
    super.key,
    required this.title,
    required this.onEdit,
    required this.child,
    this.issue,
  });

  final String title;
  final VoidCallback? onEdit;
  final Widget child;
  final String? issue;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: issue == null ? title : '$title, bermasalah: $issue',
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: WargaColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: issue == null
              ? null
              : Border.all(color: WargaColors.error, width: 1.5),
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
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: WargaTextStyles.bodyStrong.copyWith(fontSize: 18),
                  ),
                ),
                TextButton(
                  onPressed: onEdit,
                  style: TextButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    alignment: Alignment.topRight,
                    padding: EdgeInsets.zero,
                  ),
                  child: Text('Ubah', style: WargaTextStyles.link),
                ),
              ],
            ),
            child,
            if (issue != null) ...[
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.error_outline_rounded,
                    size: 16,
                    color: WargaColors.error,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      issue!,
                      style: WargaTextStyles.caption.copyWith(
                        color: WargaColors.error,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
