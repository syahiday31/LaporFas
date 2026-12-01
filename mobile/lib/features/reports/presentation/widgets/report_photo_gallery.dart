import 'package:flutter/material.dart';

import '../../../../app/theme/warga_colors.dart';
import '../../domain/entities/report.dart';
import 'report_media_url.dart';

class ReportPhotoGallery extends StatefulWidget {
  const ReportPhotoGallery({super.key, required this.photos});

  final List<ReportPhoto> photos;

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
        child: Container(
          decoration: BoxDecoration(
            color: WargaColors.surfaceMuted,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            Icons.image_outlined,
            color: WargaColors.textDark.withValues(alpha: 0.4),
          ),
        ),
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
                  child: _Photo(url: widget.photos.first.url),
                )
              : PageView.builder(
                  onPageChanged: (index) => setState(() => _index = index),
                  itemCount: widget.photos.length,
                  itemBuilder: (_, index) => ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: _Photo(url: widget.photos[index].url),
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
  const _Photo({required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    return Image.network(
      resolveReportMediaUrl(url),
      fit: BoxFit.cover,
      cacheWidth: 1280,
      loadingBuilder: (_, child, progress) {
        if (progress == null) return child;
        return _fallback();
      },
      errorBuilder: (_, _, _) => _fallback(),
    );
  }

  Widget _fallback() {
    return Container(
      color: WargaColors.surfaceMuted,
      child: Icon(
        Icons.image_outlined,
        color: WargaColors.textDark.withValues(alpha: 0.4),
      ),
    );
  }
}
