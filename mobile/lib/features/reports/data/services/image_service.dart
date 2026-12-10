import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../../domain/report_messages.dart';
import '../../domain/report_rules.dart';

class PhotoException implements Exception {
  final String message;
  final bool cameraDenied;

  const PhotoException(this.message, {this.cameraDenied = false});
}

class ImageService {
  final ImagePicker _picker = ImagePicker();

  Future<String?> takePhoto() async {
    try {
      final photo = await _picker.pickImage(source: ImageSource.camera);
      return photo?.path;
    } on PlatformException catch (error) {
      if (error.code == 'camera_access_denied') {
        throw const PhotoException(
          ReportMessages.cameraDenied,
          cameraDenied: true,
        );
      }
      throw const PhotoException(ReportMessages.photoProcessFailed);
    } catch (_) {
      throw const PhotoException(ReportMessages.photoProcessFailed);
    }
  }

  Future<List<String>> pickFromGallery({required int maxCount}) async {
    try {
      final photos = await _picker.pickMultiImage(limit: maxCount);
      return photos.map((photo) => photo.path).toList();
    } catch (_) {
      return [];
    }
  }

  Future<String> processPhoto(String sourcePath) async {
    if (!ReportRules.isAllowedPhotoName(sourcePath)) {
      throw const PhotoException(ReportMessages.invalidPhoto);
    }
    try {
      final documents = await getApplicationDocumentsDirectory();
      final folder = Directory('${documents.path}/report_photos');
      await folder.create(recursive: true);
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final targetPath = '${folder.path}/$timestamp.jpg';

      XFile? result;
      for (final quality in const [80, 60, 40]) {
        result = await FlutterImageCompress.compressAndGetFile(
          sourcePath,
          targetPath,
          minWidth: ReportRules.compressMaxSide,
          minHeight: ReportRules.compressMaxSide,
          quality: quality,
          autoCorrectionAngle: true,
          keepExif: false,
          format: CompressFormat.jpeg,
        );
        if (result == null) continue;
        final file = File(result.path);
        if (await file.length() <= ReportRules.maxPhotoBytes) {
          return file.path;
        }
      }
      if (result != null) {
        await discard([result.path]);
      }
      throw const PhotoException(ReportMessages.invalidPhoto);
    } on PhotoException {
      rethrow;
    } catch (_) {
      throw const PhotoException(ReportMessages.photoProcessFailed);
    }
  }

  Future<void> discard(List<String> paths) async {
    for (final path in paths) {
      try {
        await File(path).delete();
      } catch (_) {}
    }
  }
}
