import 'dart:io';

import 'package:flutter/material.dart';

import '../../../../app/theme/warga_colors.dart';
import '../../../../app/theme/warga_text_styles.dart';
import '../../../../shared/widgets/dashed_border_box.dart';
import '../../../../shared/widgets/warga_buttons.dart';
import '../../domain/report_rules.dart';
import '../providers/create_report_controller.dart';

class PhotoStep extends StatelessWidget {
  const PhotoStep({
    super.key,
    required this.controller,
    required this.onMessage,
  });

  final CreateReportController controller;
  final ValueChanged<String> onMessage;

  @override
  Widget build(BuildContext context) {
    final paths = controller.photoPaths;
    final canAdd = controller.canAddPhoto;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'Tambahkan foto',
          style: WargaTextStyles.screenTitle.copyWith(fontSize: 24),
        ),
        const SizedBox(height: 4),
        Text('Minimal 1, maksimal 3 foto', style: WargaTextStyles.body),
        const SizedBox(height: 16),
        WargaPrimaryButton(
          label: 'Ambil Foto',
          icon: Icons.photo_camera_rounded,
          onPressed: canAdd
              ? () async {
                  final message = await controller.addPhotoFromCamera();
                  if (message != null) onMessage(message);
                }
              : null,
        ),
        TextButton(
          onPressed: canAdd
              ? () async {
                  final message = await controller.addPhotosFromGallery();
                  if (message != null) onMessage(message);
                }
              : null,
          style: TextButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
            foregroundColor: canAdd
                ? WargaColors.primary
                : WargaColors.textDark.withValues(alpha: 0.4),
          ),
          child: Text(
            'Pilih dari galeri',
            style: WargaTextStyles.link.copyWith(
              color: canAdd
                  ? WargaColors.primary
                  : WargaColors.textDark.withValues(alpha: 0.4),
            ),
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: Text('${paths.length}/3 foto', style: WargaTextStyles.body),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (var index = 0; index < paths.length; index++)
              _PhotoPreview(
                path: paths[index],
                onRemove: () => controller.removePhoto(index),
              ),
            if (controller.isProcessingPhoto)
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: WargaColors.surfaceMuted,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Center(
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2.5),
                  ),
                ),
              ),
            if (paths.length + (controller.isProcessingPhoto ? 1 : 0) <
                ReportRules.maxPhotos)
              for (
                var i = 0;
                i <
                    ReportRules.maxPhotos -
                        paths.length -
                        (controller.isProcessingPhoto ? 1 : 0);
                i++
              )
                SizedBox(
                  width: 100,
                  height: 100,
                  child: InkWell(
                    onTap: canAdd
                        ? () async {
                            final message = await controller
                                .addPhotoFromCamera();
                            if (message != null) onMessage(message);
                          }
                        : null,
                    child: DashedBorderBox(
                      child: Icon(
                        Icons.add_rounded,
                        size: 32,
                        color: WargaColors.primary,
                      ),
                    ),
                  ),
                ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          'Foto dikompres otomatis dan data lokasi tersembunyi di dalam foto dihapus.',
          style: WargaTextStyles.caption,
        ),
      ],
    );
  }
}

class _PhotoPreview extends StatelessWidget {
  const _PhotoPreview({required this.path, required this.onRemove});

  final String path;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 100,
      height: 100,
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.file(
              File(path),
              width: 100,
              height: 100,
              fit: BoxFit.cover,
              cacheWidth: 200,
              cacheHeight: 200,
              errorBuilder: (_, _, _) => Container(
                width: 100,
                height: 100,
                color: WargaColors.surfaceMuted,
                child: Icon(
                  Icons.image_outlined,
                  color: WargaColors.textDark.withValues(alpha: 0.4),
                ),
              ),
            ),
          ),
          Positioned(
            right: 0,
            top: 0,
            child: Semantics(
              button: true,
              label: 'Hapus foto',
              child: InkResponse(
                onTap: onRemove,
                radius: 24,
                child: Tooltip(
                  message: 'Hapus foto',
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xCC303846),
                    ),
                    child: const Icon(
                      Icons.close_rounded,
                      size: 16,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
