import 'dart:async';

import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

enum LocationPermissionState { granted, denied, deniedForever, serviceDisabled }

class LocationFix {
  final double latitude;
  final double longitude;

  const LocationFix({required this.latitude, required this.longitude});
}

class LocationService {
  static final RegExp _plusCodePattern = RegExp(
    r'^[23456789CFGHJMPQRVWX]{4,8}\+[23456789CFGHJMPQRVWX]{2,4}$',
    caseSensitive: false,
  );

  /// Merapikan hasil geocoding dengan membuang Google Plus Code (mis. M8VQ+V2M)
  /// serta menghapus bagian alamat yang terduplikasi.
  static String? formatPlacemarkParts(List<String?> rawParts) {
    final result = <String>[];
    final seen = <String>{};

    for (final raw in rawParts) {
      if (raw == null) continue;
      for (final segment in raw.split(',')) {
        final value = segment.trim();
        if (value.isEmpty || _plusCodePattern.hasMatch(value)) continue;
        // Abaikan kode pos di akhir segmen saat cek duplikasi (mis. "West Java 41371" vs "West Java").
        final dedupKey = value
            .toLowerCase()
            .replaceFirst(RegExp(r'\s+\d{4,6}$'), '');
        if (seen.add(dedupKey)) {
          result.add(value);
        }
      }
    }

    return result.isEmpty ? null : result.join(', ');
  }

  Future<LocationPermissionState> checkPermission() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return LocationPermissionState.serviceDisabled;
    }
    return _mapPermission(await Geolocator.checkPermission());
  }

  Future<LocationPermissionState> requestPermission() async {
    return _mapPermission(await Geolocator.requestPermission());
  }

  Future<LocationFix?> getCurrentPosition() async {
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );
      return LocationFix(
        latitude: position.latitude,
        longitude: position.longitude,
      );
    } on TimeoutException {
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<String?> reverseGeocode(double lat, double lng) async {
    try {
      final placemarks = await Geocoding()
          .placemarkFromCoordinates(lat, lng)
          .timeout(const Duration(seconds: 8));
      if (placemarks.isEmpty) return null;
      final placemark = placemarks.first;
      return formatPlacemarkParts(<String?>[
        placemark.street,
        placemark.subLocality,
        placemark.locality,
        placemark.subAdministrativeArea,
        placemark.administrativeArea,
      ]);
    } catch (_) {
      return null;
    }
  }

  Future<void> openAppSettings() async {
    await Geolocator.openAppSettings();
  }

  Future<void> openLocationSettings() async {
    await Geolocator.openLocationSettings();
  }

  LocationPermissionState _mapPermission(LocationPermission permission) {
    switch (permission) {
      case LocationPermission.always:
      case LocationPermission.whileInUse:
        return LocationPermissionState.granted;
      case LocationPermission.deniedForever:
        return LocationPermissionState.deniedForever;
      case LocationPermission.denied:
      case LocationPermission.unableToDetermine:
        return LocationPermissionState.denied;
    }
  }
}
