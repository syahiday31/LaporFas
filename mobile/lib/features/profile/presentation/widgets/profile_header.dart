import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../app/theme/warga_colors.dart';
import '../../../../app/theme/warga_text_styles.dart';

class ProfileHeader extends StatelessWidget {
  const ProfileHeader({
    super.key,
    required this.safeTop,
    this.showWordmark = true,
    this.onBack,
  });

  final double safeTop;
  final bool showWordmark;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: safeTop + 142,
      width: double.infinity,
      child: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: _ProfileHeaderPainter())),
          if (onBack != null)
            Positioned(
              left: 4,
              top: safeTop + 8,
              child: IconButton(
                onPressed: onBack,
                icon: const Icon(Icons.arrow_back, color: WargaColors.textDark),
                tooltip: 'Kembali',
              ),
            ),
          if (showWordmark)
            Positioned(
              left: 22,
              top: safeTop + 14,
              child: Row(
                children: [
                  SvgPicture.asset(
                    'assets/images/logo_laporfas.svg',
                    width: 36,
                    height: 38,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'LaporFas',
                    style: WargaTextStyles.screenTitle.copyWith(fontSize: 24),
                  ),
                ],
              ),
            )
          else
            Positioned(
              top: safeTop + 6,
              left: 0,
              right: 0,
              child: Center(
                child: SizedBox(
                  width: 48,
                  height: 50,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned.fill(
                        child: SvgPicture.asset(
                          'assets/images/logo_laporfas.svg',
                        ),
                      ),
                      const Positioned(
                        right: -3,
                        bottom: -1,
                        child: CircleAvatar(
                          radius: 11,
                          backgroundColor: WargaColors.accent,
                          child: Icon(
                            Icons.priority_high_rounded,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({super.key, this.editable = false});

  final bool editable;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 82,
      height: 82,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFE7EDF6),
              border: Border.all(color: Colors.white, width: 3),
            ),
            child: const Center(
              child: Icon(
                Icons.person_rounded,
                color: Color(0xFFB8C6D9),
                size: 46,
              ),
            ),
          ),
          if (editable)
            const Positioned(
              right: -2,
              bottom: 3,
              child: CircleAvatar(
                radius: 12,
                backgroundColor: WargaColors.primary,
                child: Icon(
                  Icons.camera_alt_rounded,
                  color: Colors.white,
                  size: 14,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ProfileHeaderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final skylineBottom = size.height - 38;
    final buildings = [
      (0.66, 34.0, 13.0),
      (0.70, 56.0, 15.0),
      (0.75, 43.0, 12.0),
      (0.79, 74.0, 16.0),
      (0.84, 49.0, 13.0),
      (0.88, 94.0, 16.0),
      (0.93, 62.0, 13.0),
      (0.97, 40.0, 15.0),
    ];
    final skylinePaint = Paint()..color = const Color(0xFFDCE8FB);
    for (final building in buildings) {
      final rect = Rect.fromLTWH(
        size.width * building.$1,
        skylineBottom - building.$2,
        size.width * 0.045,
        building.$2,
      );
      canvas.drawRect(rect, skylinePaint);
      canvas.drawRect(
        Rect.fromLTWH(rect.left + 3, rect.top + 6, 2, 8),
        Paint()..color = const Color(0xFFCADCF7),
      );
    }

    final blueWave = Path()
      ..moveTo(0, size.height - 78)
      ..cubicTo(
        size.width * 0.24,
        size.height - 89,
        size.width * 0.43,
        size.height - 79,
        size.width * 0.62,
        size.height - 57,
      )
      ..cubicTo(
        size.width * 0.78,
        size.height - 41,
        size.width * 0.91,
        size.height - 39,
        size.width,
        size.height - 45,
      )
      ..lineTo(size.width, size.height - 28)
      ..cubicTo(
        size.width * 0.71,
        size.height - 16,
        size.width * 0.34,
        size.height - 29,
        0,
        size.height - 34,
      )
      ..close();
    canvas.drawPath(blueWave, Paint()..color = WargaColors.primary);

    final yellowWave = Path()
      ..moveTo(size.width * 0.4, size.height - 64)
      ..cubicTo(
        size.width * 0.58,
        size.height - 58,
        size.width * 0.73,
        size.height - 40,
        size.width,
        size.height - 51,
      )
      ..lineTo(size.width, size.height - 29)
      ..cubicTo(
        size.width * 0.74,
        size.height - 16,
        size.width * 0.58,
        size.height - 33,
        size.width * 0.4,
        size.height - 36,
      )
      ..close();
    canvas.drawPath(yellowWave, Paint()..color = WargaColors.accent);
  }

  @override
  bool shouldRepaint(covariant _ProfileHeaderPainter oldDelegate) => false;
}
