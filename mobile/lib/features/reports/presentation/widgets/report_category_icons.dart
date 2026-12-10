import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../app/theme/warga_colors.dart';

String? categoryAssetForCategory(String name) {
  switch (name.toLowerCase()) {
    case 'jalan berlubang':
      return 'assets/images/category_road.png';
    case 'lampu jalan mati':
      return 'assets/images/lampu_jalan_mati.svg';
    case 'drainase tersumbat':
      return 'assets/images/category_drainage.png';
    case 'rambu rusak':
      return 'assets/images/category_sign.png';
    case 'fasilitas taman':
      return 'assets/images/category_park.png';
    default:
      return null;
  }
}

IconData iconForCategory(String name) {
  switch (name.toLowerCase()) {
    case 'jalan berlubang':
      return Icons.edit_road_rounded;
    case 'lampu jalan mati':
      return Icons.lightbulb_outline_rounded;
    case 'drainase tersumbat':
      return Icons.water_drop_outlined;
    case 'rambu rusak':
      return Icons.signpost_outlined;
    case 'fasilitas taman':
      return Icons.park_outlined;
    case 'lainnya':
      return Icons.more_horiz_rounded;
    default:
      return Icons.report_problem_outlined;
  }
}

/// Menampilkan ilustrasi kategori (SVG/PNG) atau ikon fallback (mis. titik tiga untuk Lainnya).
class CategoryIconVisual extends StatelessWidget {
  const CategoryIconVisual({
    super.key,
    required this.categoryName,
    this.size = 60,
    this.iconSize = 44,
    this.iconColor = const Color(0xFF64748B),
    this.assetErrorIconColor = WargaColors.primaryDark,
  });

  final String categoryName;
  final double size;
  final double iconSize;
  final Color iconColor;
  final Color assetErrorIconColor;

  @override
  Widget build(BuildContext context) {
    final asset = categoryAssetForCategory(categoryName);

    return SizedBox(
      width: size,
      height: size,
      child: Builder(
        builder: (_) {
          if (asset != null) {
            if (asset.endsWith('.svg')) {
              return SvgPicture.asset(asset, fit: BoxFit.contain);
            }
            return Image.asset(
              asset,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => Icon(
                iconForCategory(categoryName),
                size: iconSize,
                color: assetErrorIconColor,
              ),
            );
          }
          return Icon(
            iconForCategory(categoryName),
            size: iconSize,
            color: iconColor,
          );
        },
      ),
    );
  }
}
