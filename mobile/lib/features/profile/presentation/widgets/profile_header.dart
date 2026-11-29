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
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 61,
            child: SvgPicture.asset(
              'assets/images/loginpage_city.svg',
              fit: BoxFit.fill,
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: -25,
            height: 47,
            child: SvgPicture.asset(
              'assets/images/loginpage_material.svg',
              fit: BoxFit.fill,
            ),
          ),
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
