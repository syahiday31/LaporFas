import 'package:flutter/material.dart';

import '../../../../app/theme/warga_colors.dart';
import '../../domain/entities/report.dart';
import 'report_category_icons.dart';
import 'report_media_url.dart';

class ReportPhotoGallery extends StatefulWidget {
  const ReportPhotoGallery({
    super.key,
    required this.photos,
    this.fallbackCategoryName,
  });

  final List<ReportPhoto> photos;
  final String? fallbackCategoryName;

  @override
  State<ReportPhotoGallery> createState() => _ReportPhotoGalleryState();
}

class _ReportPhotoGalleryState extends State<ReportPhotoGallery> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    if (widget.photos.isEmpty) {
      return AspectRatio(
        aspectRatio: 16 / 9,
        child: _FallbackBox(categoryName: widget.fallbackCategoryName),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AspectRatio(
          aspectRatio: 16 / 9,
          child: widget.photos.length == 1
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: _Photo(
                    url: widget.photos.first.url,
                    fallbackCategoryName: widget.fallbackCategoryName,
                  ),
                )
              : PageView.builder(
                  onPageChanged: (index) => setState(() => _index = index),
                  itemCount: widget.photos.length,
                  itemBuilder: (_, index) => ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: _Photo(
                      url: widget.photos[index].url,
                      fallbackCategoryName: widget.fallbackCategoryName,
                    ),
                  ),
                ),
        ),
        if (widget.photos.length > 1) ...[
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < widget.photos.length; i++)
                Container(
                  key: Key('photo-dot-$i'),
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i == _index
                        ? WargaColors.primary
                        : WargaColors.divider,
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _Photo extends StatelessWidget {
  const _Photo({required this.url, this.fallbackCategoryName});

  final String url;
  final String? fallbackCategoryName;

  @override
  Widget build(BuildContext context) {
    final resolved = resolveReportMediaUrl(url);
    if (resolved.isEmpty) {
      return _FallbackBox(categoryName: fallbackCategoryName);
    }
    return Image.network(
      resolved,
      fit: BoxFit.cover,
      cacheWidth: 1280,
      loadingBuilder: (_, child, progress) {
        if (progress == null) return child;
        return Container(
          color: WargaColors.surfaceMuted,
          alignment: Alignment.center,
          child: const SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: WargaColors.primary,
            ),
          ),
        );
      },
      errorBuilder: (_, _, _) =>
          _FallbackBox(categoryName: fallbackCategoryName),
    );
  }
}

class _FallbackBox extends StatelessWidget {
  const _FallbackBox({this.categoryName});

  final String? categoryName;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: WargaColors.surfaceMuted,
        borderRadius: BorderRadius.circular(12),
      ),
      alignment: Alignment.center,
      child: categoryName == null
          ? Icon(
              Icons.image_outlined,
              color: WargaColors.textDark.withValues(alpha: 0.4),
            )
          : CategoryIconVisual(
              categoryName: categoryName!,
              size: 72,
              iconSize: 48,
            ),
    );
  }
}
