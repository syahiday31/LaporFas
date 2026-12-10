import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';

class CityWave extends StatelessWidget {
  const CityWave({super.key, required this.height});
  final double height;
  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    width: double.infinity,
    child: CustomPaint(painter: _CityPainter()),
  );
}

class _CityPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final pale = Paint()..color = AppColors.skyline;
    for (var i = 0; i < 30; i++) {
      final w = size.width / 30;
      final h = size.height * (.2 + (i * 17 % 40) / 100);
      canvas.drawRect(
        Rect.fromLTWH(i * w, size.height * .52 - h, w * .7, h),
        pale,
      );
    }
    final blue = Path()
      ..moveTo(0, size.height * .65)
      ..cubicTo(
        size.width * .28,
        size.height * .4,
        size.width * .63,
        size.height * .9,
        size.width,
        size.height * .57,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(blue, Paint()..color = AppColors.primary);
    final yellow = Path()
      ..moveTo(0, size.height * .83)
      ..cubicTo(
        size.width * .3,
        size.height * .7,
        size.width * .7,
        size.height,
        size.width,
        size.height * .78,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(yellow, Paint()..color = AppColors.yellow);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
