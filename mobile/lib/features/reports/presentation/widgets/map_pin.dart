import 'package:flutter/material.dart';

import '../../../../app/theme/warga_colors.dart';

class MapPin extends StatelessWidget {
  const MapPin({super.key, this.lifted = false, this.scale = 1});

  final bool lifted;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final size = 56.0 * scale;
    return SizedBox(
      width: size,
      height: size + 5,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          AnimatedSlide(
            duration: const Duration(milliseconds: 150),
            offset: lifted ? const Offset(0, -8 / 56) : Offset.zero,
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: WargaColors.primary,
                shape: BoxShape.circle,
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x33000000),
                    blurRadius: 6,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Align(
                alignment: Alignment.topCenter,
                child: Container(
                  width: size * 0.36,
                  height: size * 0.36,
                  margin: EdgeInsets.only(top: size * 0.18),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            child: Container(
              width: 14 * scale,
              height: 5 * scale,
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
