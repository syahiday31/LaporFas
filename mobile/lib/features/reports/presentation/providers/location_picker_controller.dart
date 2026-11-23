import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../data/services/location_service.dart';
import '../../domain/entities/location_selection.dart';
import '../../domain/report_rules.dart';

enum LocatePhase { idle, locating, located, unavailable }

enum LocationStartAction { none, askPermission }

class LocationPickerController extends ChangeNotifier {
  LocationPickerController({
    required this.location,
    LocationSelection? initial,
    this.geocodeDebounce = const Duration(milliseconds: 600),
  }) : _initial = initial,
       latitude = initial?.latitude ?? LocationPickerController.defaultLatitude,
       longitude =
           initial?.longitude ?? LocationPickerController.defaultLongitude,
       address = initial?.address ?? '';

  static const double defaultLatitude = -6.3015;
  static const double defaultLongitude = 107.3376;

  final LocationService location;
  final Duration geocodeDebounce;

  double latitude;
  double longitude;
  String address;
  LocatePhase phase = LocatePhase.idle;
  bool isGeocoding = false;
  int centerVersion = 0;

  Timer? _geocodeTimer;
  int _geocodeRequestId = 0;
  bool _addressEdited = false;
  bool _disposed = false;

  bool get showUnavailableBanner => phase == LocatePhase.unavailable;
  bool get isOutsideIndonesia =>
      !ReportRules.isInIndonesia(latitude, longitude);
  bool get canConfirm => !isOutsideIndonesia && !isGeocoding;

  Future<LocationStartAction> begin() async {
    if (_initial != null) return LocationStartAction.none;
    return _startLocating();
  }

  final LocationSelection? _initial;

  Future<LocationStartAction> useMyLocation() async {
    return _startLocating();
  }

  Future<LocationStartAction> _startLocating() async {
    final permission = await location.checkPermission();
    switch (permission) {
      case LocationPermissionState.granted:
        await locate();
        return LocationStartAction.none;
      case LocationPermissionState.denied:
        return LocationStartAction.askPermission;
      case LocationPermissionState.deniedForever:
      case LocationPermissionState.serviceDisabled:
        phase = LocatePhase.unavailable;
        _notify();
        return LocationStartAction.none;
    }
  }

  Future<void> onPermissionDialogResult(bool allowed) async {
    if (!allowed) {
      phase = LocatePhase.unavailable;
      _notify();
      return;
    }
    final permission = await location.requestPermission();
    if (permission == LocationPermissionState.granted) {
      await locate();
    } else {
      phase = LocatePhase.unavailable;
      _notify();
    }
  }

  Future<void> locate() async {
    phase = LocatePhase.locating;
    _notify();
    final fix = await location.getCurrentPosition();
    if (_disposed) return;
    if (fix == null) {
      phase = LocatePhase.unavailable;
      _notify();
      return;
    }
    latitude = fix.latitude;
    longitude = fix.longitude;
    phase = LocatePhase.located;
    centerVersion++;
    _notify();
    await _geocode();
  }

  void onMapMoved(double lat, double lng) {
    latitude = lat;
    longitude = lng;
    _geocodeTimer?.cancel();
    _geocodeTimer = null;
    ++_geocodeRequestId;
    if (!ReportRules.isInIndonesia(lat, lng)) {
      isGeocoding = false;
      _notify();
      return;
    }
    _geocodeTimer = Timer(geocodeDebounce, () {
      _geocode();
    });
    _notify();
  }

  void setAddress(String value) {
    address = value;
    _addressEdited = true;
    _notify();
  }

  Future<void> _geocode() async {
    if (_disposed) return;
    ++_geocodeRequestId;
    final requestId = _geocodeRequestId;
    final lat = latitude;
    final lng = longitude;
    isGeocoding = true;
    _notify();
    final result = await location.reverseGeocode(lat, lng);
    if (_disposed || requestId != _geocodeRequestId) return;
    if (result != null) {
      address = result;
      _addressEdited = false;
    } else if (!_addressEdited) {
      address = '';
    }
    isGeocoding = false;
    _notify();
  }

  LocationSelection? confirm() {
    if (!canConfirm) return null;
    final trimmed = address.trim();
    return LocationSelection(
      latitude: latitude,
      longitude: longitude,
      address: trimmed.isEmpty ? null : trimmed,
    );
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _geocodeTimer?.cancel();
    super.dispose();
  }
}
