import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../app/theme/app_theme.dart';

class BrandHeader extends StatelessWidget {
  const BrandHeader({
    super.key,
    this.center = false,
    this.compact = false,
    this.hideTagline = false,
  });

  final bool center;
  final bool compact;
  final bool hideTagline;

  @override
  Widget build(BuildContext context) {
    final logo = SvgPicture.asset(
      'assets/images/logo_laporfas.svg',
      width: compact ? 35 : 66,
      height: compact ? 35 : 66,
    );

    final name = Text.rich(
      TextSpan(
        style: TextStyle(
          fontSize: compact ? 27 : 29,
          fontWeight: FontWeight.w700,
          color: AppColors.darkBlue,
        ),
        children: const [
          TextSpan(text: 'Lapor'),
          TextSpan(
            text: 'Fas',
            style: TextStyle(color: AppColors.primary),
          ),
        ],
      ),
    );

    final content = [
      logo,
      if (center) const SizedBox(height: 3) else const SizedBox(width: 7),
      name,
    ];

    if (!center) {
      return Row(mainAxisSize: MainAxisSize.min, children: content);
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ...content,
        if (!compact) ...[
          const SizedBox(height: 3),

          // Hanya tagline yang dianimasikan.
          // Logo dan nama LaporFas tidak ikut menghilang.
          AnimatedOpacity(
            opacity: hideTagline ? 0.0 : 1.0,
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeInOut,
            child: IgnorePointer(
              ignoring: hideTagline,
              child: const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Laporkan Kerusakan',
                    style: TextStyle(color: AppColors.muted, fontSize: 11),
                  ),
                  Text(
                    'Wujudkan Lingkungan Lebih Baik.',
                    style: TextStyle(color: AppColors.muted, fontSize: 11),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
