import 'package:flutter/material.dart';

import '../../../../app/theme/warga_colors.dart';
import '../../domain/entities/report.dart';
import 'report_media_url.dart';

class ReportPhotoGallery extends StatefulWidget {
  const ReportPhotoGallery({
    super.key,
    required this.photos,
    this.thumbnailUrl,
  });

  final List<ReportPhoto> photos;
  final String? thumbnailUrl;

  @override
  State<ReportPhotoGallery> createState() => _ReportPhotoGalleryState();
}

class _ReportPhotoGalleryState extends State<ReportPhotoGallery> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final galleryPhotos = widget.photos.isNotEmpty
        ? widget.photos
        : widget.thumbnailUrl != null && widget.thumbnailUrl!.trim().isNotEmpty
        ? [ReportPhoto(id: 'thumbnail', url: widget.thumbnailUrl!)]
        : const <ReportPhoto>[];

    if (galleryPhotos.isEmpty) {
      return AspectRatio(aspectRatio: 16 / 9, child: const _FallbackBox());
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AspectRatio(
          aspectRatio: 16 / 9,
          child: galleryPhotos.length == 1
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: _Photo(url: galleryPhotos.first.url),
                )
              : PageView.builder(
                  onPageChanged: (index) => setState(() => _index = index),
                  itemCount: galleryPhotos.length,
                  itemBuilder: (_, index) => ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: _Photo(url: galleryPhotos[index].url),
                  ),
                ),
        ),
        if (galleryPhotos.length > 1) ...[
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < galleryPhotos.length; i++)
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
  const _Photo({required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    final resolved = resolveReportMediaUrl(url);
    if (resolved.isEmpty) {
      return const _FallbackBox();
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
      errorBuilder: (_, _, _) => const _FallbackBox(),
    );
  }
}

class _FallbackBox extends StatelessWidget {
  const _FallbackBox();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: WargaColors.surfaceMuted,
        borderRadius: BorderRadius.circular(12),
      ),
      alignment: Alignment.center,
      child: Icon(
        Icons.image_outlined,
        color: WargaColors.textDark.withValues(alpha: 0.4),
      ),
    );
  }
}
