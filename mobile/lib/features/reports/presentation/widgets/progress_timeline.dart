import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/warga_colors.dart';
import '../../../../app/theme/warga_text_styles.dart';
import '../../domain/entities/report_status.dart';
import '../../domain/report_timeline.dart';

class ProgressTimeline extends StatelessWidget {
  const ProgressTimeline({super.key, required this.steps});

  final List<TimelineStep> steps;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < steps.length; i++) ...[
          _TimelineRow(
            step: steps[i],
            index: i,
            drawLine: i < steps.length - 1,
            lineColor:
                i < steps.length - 1 && steps[i].reached && steps[i + 1].reached
                ? WargaColors.primary
                : WargaColors.divider,
          ),
        ],
      ],
    );
  }
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({
    required this.step,
    required this.index,
    required this.drawLine,
    required this.lineColor,
  });

  final TimelineStep step;
  final int index;
  final bool drawLine;
  final Color lineColor;

  Color get dotColor {
    if (!step.reached) return const Color(0xFFE3E8F2);
    if (!step.isCurrent) return WargaColors.primary;
    return switch (step.status) {
      ReportStatus.menungguVerifikasi => WargaColors.primary,
      ReportStatus.diproses => WargaColors.accent,
      ReportStatus.selesai => WargaColors.statusDoneFg,
      ReportStatus.ditolak => WargaColors.error,
    };
  }

  @override
  Widget build(BuildContext context) {
    final time = step.time == null
        ? null
        : DateFormat('d MMM yyyy, HH.mm', 'id_ID').format(step.time!);
    final semantics = step.reached
        ? '${step.title}, ${time ?? ''}${step.note == null || step.note!.isEmpty ? '' : ', ${step.note}'}'
        : '${step.title}, belum tercapai';

    return Semantics(
      label: semantics,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 22,
              child: Column(
                children: [
                  Container(
                    key: Key('timeline-dot-$index'),
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: dotColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  if (drawLine)
                    Expanded(
                      child: Container(
                        key: Key('timeline-line-$index'),
                        width: 2,
                        color: lineColor,
                      ),
                    )
                  else
                    const Expanded(child: SizedBox()),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            step.title,
                            style: WargaTextStyles.bodyStrong.copyWith(
                              fontSize: 14,
                              color: step.reached
                                  ? WargaColors.textDark
                                  : WargaColors.textDark.withValues(
                                      alpha: 0.35,
                                    ),
                            ),
                          ),
                        ),
                        if (time != null)
                          Text(
                            time,
                            style: WargaTextStyles.caption.copyWith(
                              fontSize: 11,
                              color: WargaColors.textDark.withValues(
                                alpha: 0.6,
                              ),
                            ),
                          ),
                      ],
                    ),
                    if (step.note != null && step.note!.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        step.note!,
                        style: WargaTextStyles.caption.copyWith(fontSize: 12),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
