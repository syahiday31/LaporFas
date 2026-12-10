import 'package:flutter/material.dart';

import '../../../../app/theme/warga_colors.dart';

class ReportCardSkeleton extends StatefulWidget {
  const ReportCardSkeleton({super.key});

  @override
  State<ReportCardSkeleton> createState() => _ReportCardSkeletonState();
}

class _ReportCardSkeletonState extends State<ReportCardSkeleton>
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

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, _) {
        final opacity = 0.5 + (_controller.value * 0.5);
        return Opacity(
          opacity: opacity,
          child: Container(
            constraints: const BoxConstraints(minHeight: 96),
            decoration: BoxDecoration(
              color: WargaColors.surface,
              borderRadius: BorderRadius.circular(16),
            ),
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: WargaColors.surfaceMuted,
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _line(width: 150, height: 14),
                      const SizedBox(height: 8),
                      _line(width: 110, height: 12),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _line(width: 74, height: 11),
                          Container(
                            width: 86,
                            height: 28,
                            decoration: BoxDecoration(
                              color: WargaColors.surfaceMuted,
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ],
                      ),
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

  Widget _line({required double width, required double height}) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: WargaColors.surfaceMuted,
        borderRadius: BorderRadius.circular(height / 2),
      ),
    );
  }
}
