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
      final parts = <String?>[
        placemark.street,
        placemark.subLocality,
        placemark.locality,
        placemark.subAdministrativeArea,
        placemark.administrativeArea,
      ];
      final result = <String>[];
      for (final part in parts) {
        final value = part?.trim() ?? '';
        if (value.isEmpty) continue;
        if (result.isEmpty || result.last != value) result.add(value);
      }
      return result.isEmpty ? null : result.join(', ');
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
