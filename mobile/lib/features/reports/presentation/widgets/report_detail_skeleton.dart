import 'package:flutter/material.dart';

import '../../../../app/theme/warga_colors.dart';

class ReportDetailSkeleton extends StatefulWidget {
  const ReportDetailSkeleton({super.key});

  @override
  State<ReportDetailSkeleton> createState() => _ReportDetailSkeletonState();
}

class _ReportDetailSkeletonState extends State<ReportDetailSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget line({double width = double.infinity, double height = 12}) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: WargaColors.surfaceMuted,
        borderRadius: BorderRadius.circular(height / 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, _) {
        return Opacity(
          opacity: 0.5 + (_controller.value * 0.5),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 140,
                  height: 40,
                  decoration: BoxDecoration(
                    color: WargaColors.surfaceMuted,
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                const SizedBox(height: 8),
                line(width: 200, height: 12),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: WargaColors.surface,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AspectRatio(
                        aspectRatio: 16 / 9,
                        child: Container(
                          decoration: BoxDecoration(
                            color: WargaColors.surfaceMuted,
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      line(width: 180),
                      const SizedBox(height: 8),
                      line(width: 240),
                      const SizedBox(height: 12),
                      line(width: 200),
                      const SizedBox(height: 8),
                      line(width: 280),
                      const SizedBox(height: 16),
                      for (var i = 0; i < 3; i++) ...[
                        Row(
                          children: [
                            Container(
                              width: 14,
                              height: 14,
                              decoration: const BoxDecoration(
                                color: WargaColors.surfaceMuted,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 12),
                            line(width: 160),
                          ],
                        ),
                        if (i < 2) const SizedBox(height: 18),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
