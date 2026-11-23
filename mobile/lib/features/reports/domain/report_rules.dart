import 'report_messages.dart';

class ReportRules {
  ReportRules._();

  static const int minPhotos = 1;
  static const int maxPhotos = 3;
  static const int maxPhotoBytes = 2 * 1024 * 1024;
  static const int descriptionMin = 10;
  static const int descriptionMax = 500;
  static const double latMin = -11.0;
  static const double latMax = 6.0;
  static const double lngMin = 95.0;
  static const double lngMax = 141.0;
  static const int compressMaxSide = 1280;
  static const int compressQuality = 80;
  static const List<String> allowedExtensions = ['jpg', 'jpeg', 'png'];

  static bool isInIndonesia(double lat, double lng) {
    return lat >= latMin && lat <= latMax && lng >= lngMin && lng <= lngMax;
  }

  static String? validateDescription(String? raw) {
    final value = raw?.trim() ?? '';
    if (value.isEmpty || value.length < descriptionMin) {
      return ReportMessages.descriptionMin;
    }
    if (value.length > descriptionMax) {
      return ReportMessages.descriptionMax;
    }
    return null;
  }

  static bool isAllowedPhotoName(String path) {
    final dot = path.lastIndexOf('.');
    if (dot < 0) return false;
    final extension = path.substring(dot + 1).toLowerCase();
    return allowedExtensions.contains(extension);
  }
}
