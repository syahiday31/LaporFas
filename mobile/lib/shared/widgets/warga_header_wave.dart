import 'package:flutter/material.dart';

import '../../app/theme/warga_colors.dart';

class WargaHeaderWave extends StatelessWidget {
  const WargaHeaderWave({super.key});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ExcludeSemantics(
        child: CustomPaint(
          size: const Size(220, 110),
          painter: _WargaHeaderWavePainter(),
        ),
      ),
    );
  }
}

class _WargaHeaderWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final blue = Path()
      ..moveTo(0, 15)
      ..cubicTo(
        size.width * 0.24,
        0,
        size.width * 0.55,
        10,
        size.width * 0.72,
        28,
      )
      ..cubicTo(size.width * 0.84, 40, size.width * 0.92, 58, size.width, 62)
      ..lineTo(size.width, 0)
      ..lineTo(0, 0)
      ..close();

    canvas.drawPath(blue, Paint()..color = WargaColors.primary);

    final yellow = Path()
      ..moveTo(size.width * 0.12, 0)
      ..cubicTo(
        size.width * 0.3,
        0,
        size.width * 0.58,
        35,
        size.width * 0.78,
        34,
      )
      ..cubicTo(size.width * 0.88, 34, size.width * 0.95, 26, size.width, 22)
      ..lineTo(size.width, 0)
      ..lineTo(size.width * 0.12, 0)
      ..close();

    canvas.drawPath(yellow, Paint()..color = WargaColors.accent);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
