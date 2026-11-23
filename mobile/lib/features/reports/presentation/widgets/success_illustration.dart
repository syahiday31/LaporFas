import 'package:flutter/material.dart';

import '../../../../app/theme/warga_colors.dart';

class SuccessIllustration extends StatefulWidget {
  const SuccessIllustration({super.key});

  @override
  State<SuccessIllustration> createState() => _SuccessIllustrationState();
}

class _SuccessIllustrationState extends State<SuccessIllustration>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;
  late final Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _scale = Tween<double>(
      begin: 0.8,
      end: 1,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _opacity = Tween<double>(begin: 0, end: 1).animate(_controller);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return Opacity(
            opacity: _opacity.value,
            child: Transform.scale(
              scale: _scale.value,
              child: SizedBox(
                width: 220,
                height: 170,
                child: CustomPaint(painter: _SuccessIllustrationPainter()),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SuccessIllustrationPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    canvas.drawCircle(center, 60, Paint()..color = WargaColors.primary);

    final check = Path()
      ..moveTo(center.dx - 30, center.dy - 2)
      ..lineTo(center.dx - 9, center.dy + 20)
      ..lineTo(center.dx + 32, center.dy - 28);
    canvas.drawPath(
      check,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    final starPainter = TextPainter(
      text: const TextSpan(
        text: '★',
        style: TextStyle(color: WargaColors.accent, fontSize: 18),
      ),
      textDirection: TextDirection.ltr,
    );
    for (final position in [
      Offset(center.dx - 72, center.dy - 48),
      Offset(center.dx + 70, center.dy - 24),
      Offset(center.dx + 58, center.dy + 48),
    ]) {
      starPainter.layout();
      starPainter.paint(
        canvas,
        position - Offset(starPainter.width / 2, starPainter.height / 2),
      );
    }

    final rayPaint = Paint()
      ..color = WargaColors.accent
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    for (final ray in [
      const Offset(1, -1),
      const Offset(1, 0),
      const Offset(1, 1),
    ]) {
      final start = center + Offset(64, -44) + ray * 6;
      canvas.drawLine(start, start + ray * 12, rayPaint);
    }
    for (final ray in [
      const Offset(-1, -1),
      const Offset(-1, 0),
      const Offset(-1, 1),
    ]) {
      final start = center + Offset(-66, 52) + ray * 6;
      canvas.drawLine(start, start + ray * 12, rayPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
