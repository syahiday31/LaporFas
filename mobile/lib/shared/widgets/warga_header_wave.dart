import 'package:flutter/material.dart';

import '../../app/theme/warga_colors.dart';

class WargaHeaderWave extends StatelessWidget {
  const WargaHeaderWave({super.key});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ExcludeSemantics(
        child: CustomPaint(
          size: const Size(260, 105),
          painter: _WargaHeaderWavePainter(),
        ),
      ),
    );
  }
}

class _WargaHeaderWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final yellow = Path()
      ..moveTo(size.width * 0.14, 0)
      ..cubicTo(
        size.width * 0.36,
        size.height * 0.14,
        size.width * 0.56,
        size.height * 0.52,
        size.width * 0.78,
        size.height * 0.68,
      )
      ..cubicTo(
        size.width * 0.88,
        size.height * 0.76,
        size.width * 0.95,
        size.height * 0.86,
        size.width,
        size.height * 0.92,
      )
      ..lineTo(size.width, 0)
      ..close();

    canvas.drawPath(yellow, Paint()..color = WargaColors.accent);

    final blue = Path()
      ..moveTo(size.width * 0.30, 0)
      ..cubicTo(
        size.width * 0.48,
        size.height * 0.12,
        size.width * 0.64,
        size.height * 0.38,
        size.width * 0.82,
        size.height * 0.48,
      )
      ..cubicTo(
        size.width * 0.90,
        size.height * 0.53,
        size.width * 0.96,
        size.height * 0.58,
        size.width,
        size.height * 0.62,
      )
      ..lineTo(size.width, 0)
      ..close();

    canvas.drawPath(blue, Paint()..color = WargaColors.primary);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
