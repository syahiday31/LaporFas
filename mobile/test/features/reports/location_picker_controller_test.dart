import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/reports/data/services/location_service.dart';
import 'package:mobile/features/reports/domain/entities/location_selection.dart';
import 'package:mobile/features/reports/presentation/providers/location_picker_controller.dart';

class FakeLocationService implements LocationService {
  LocationPermissionState permission = LocationPermissionState.granted;
  LocationPermissionState requestedPermission = LocationPermissionState.granted;
  LocationFix? fix;
  String? geocodeResult;
  int checkCalls = 0;
  int locateCalls = 0;
  int reverseCalls = 0;
  int requestCalls = 0;

  @override
  Future<LocationPermissionState> checkPermission() async {
    checkCalls++;
    return permission;
  }

  @override
  Future<LocationPermissionState> requestPermission() async {
    requestCalls++;
    return requestedPermission;
  }

  @override
  Future<LocationFix?> getCurrentPosition() async {
    locateCalls++;
    return fix;
  }

  @override
  Future<String?> reverseGeocode(double lat, double lng) async {
    reverseCalls++;
    return geocodeResult;
  }

  @override
  Future<void> openAppSettings() async {}

  @override
  Future<void> openLocationSettings() async {}
}

class _StaleLocationService implements LocationService {
  _StaleLocationService({required this.onReverse});

  final Future<String?> Function(double lat, double lng) onReverse;

  @override
  Future<LocationPermissionState> checkPermission() async =>
      LocationPermissionState.granted;
  @override
  Future<LocationPermissionState> requestPermission() async =>
      LocationPermissionState.granted;
  @override
  Future<LocationFix?> getCurrentPosition() async => null;
  @override
  Future<String?> reverseGeocode(double lat, double lng) => onReverse(lat, lng);
  @override
  Future<void> openAppSettings() async {}
  @override
  Future<void> openLocationSettings() async {}
}

void main() {
  test('begin dengan initial tidak memanggil izin/GPS', () async {
    final service = FakeLocationService();
    final controller = LocationPickerController(
      location: service,
      initial: const LocationSelection(
        latitude: -6.31,
        longitude: 107.31,
        address: 'Alamat awal',
      ),
    );
    expect(await controller.begin(), LocationStartAction.none);
    expect(controller.address, 'Alamat awal');
    expect(service.checkCalls, 0);
    expect(service.locateCalls, 0);
  });

  test('begin granted + GPS berhasil', () async {
    final service = FakeLocationService()
      ..fix = const LocationFix(latitude: -6.32, longitude: 107.32)
      ..geocodeResult = 'Jl. GPS';
    final controller = LocationPickerController(location: service);
    expect(await controller.begin(), LocationStartAction.none);
    expect(controller.phase, LocatePhase.located);
    expect(controller.latitude, -6.32);
    expect(controller.longitude, 107.32);
    expect(controller.centerVersion, 1);
    expect(controller.address, 'Jl. GPS');
    expect(controller.isGeocoding, isFalse);
  });

  test('alur denied dan request permission', () async {
    final denied = FakeLocationService()
      ..permission = LocationPermissionState.denied;
    final controller = LocationPickerController(location: denied);
    expect(await controller.begin(), LocationStartAction.askPermission);
    denied.requestedPermission = LocationPermissionState.denied;
    await controller.onPermissionDialogResult(true);
    expect(controller.phase, LocatePhase.unavailable);

    denied.requestedPermission = LocationPermissionState.granted;
    denied.fix = const LocationFix(latitude: -6.31, longitude: 107.31);
    await controller.onPermissionDialogResult(true);
    expect(controller.phase, LocatePhase.located);

    await controller.onPermissionDialogResult(false);
    expect(controller.phase, LocatePhase.unavailable);
  });

  test('deniedForever dan serviceDisabled unavailable', () async {
    for (final permission in [
      LocationPermissionState.deniedForever,
      LocationPermissionState.serviceDisabled,
    ]) {
      final service = FakeLocationService()..permission = permission;
      final controller = LocationPickerController(location: service);
      expect(await controller.begin(), LocationStartAction.none);
      expect(controller.phase, LocatePhase.unavailable);
    }
  });

  test('GPS null unavailable', () async {
    final service = FakeLocationService()..fix = null;
    final controller = LocationPickerController(location: service);
    await controller.begin();
    expect(controller.phase, LocatePhase.unavailable);
  });

  test('useMyLocation mencoba GPS walau initial ada', () async {
    final service = FakeLocationService()
      ..fix = const LocationFix(latitude: -6.31, longitude: 107.31);
    final controller = LocationPickerController(
      location: service,
      initial: const LocationSelection(latitude: -6.30, longitude: 107.30),
    );
    await controller.useMyLocation();
    expect(service.locateCalls, 1);
  });

  test('debounce geocode hanya posisi terakhir', () async {
    final service = FakeLocationService();
    final controller = LocationPickerController(
      location: service,
      geocodeDebounce: const Duration(milliseconds: 600),
    );
    controller.onMapMoved(-6.31, 107.31);
    await Future<void>.delayed(const Duration(milliseconds: 200));
    controller.onMapMoved(-6.32, 107.32);
    await Future<void>.delayed(const Duration(milliseconds: 700));
    expect(service.reverseCalls, 1);
  });

  test('lokasi luar Indonesia dan kembali ke dalam', () async {
    final service = FakeLocationService();
    final controller = LocationPickerController(location: service);
    controller.onMapMoved(40, 107);
    await Future<void>.delayed(const Duration(milliseconds: 700));
    expect(controller.isOutsideIndonesia, isTrue);
    expect(controller.canConfirm, isFalse);
    expect(service.reverseCalls, 0);

    controller.onMapMoved(-6.31, 107.31);
    await Future<void>.delayed(const Duration(milliseconds: 700));
    expect(controller.canConfirm, isTrue);
  });

  test(
    'alamat diedit dan geocode null dipertahankan atau dikosongkan',
    () async {
      final edited = FakeLocationService()
        ..geocodeResult = null
        ..fix = const LocationFix(latitude: -6.31, longitude: 107.31);
      final editedController = LocationPickerController(location: edited);
      editedController.setAddress('Alamat manual');
      await editedController.locate();
      expect(editedController.address, 'Alamat manual');

      final untouched = FakeLocationService()
        ..geocodeResult = null
        ..fix = const LocationFix(latitude: -6.31, longitude: 107.31);
      final untouchedController = LocationPickerController(location: untouched);
      await untouchedController.locate();
      expect(untouchedController.address, '');

      final overwrite = FakeLocationService()
        ..geocodeResult = 'Alamat baru'
        ..fix = const LocationFix(latitude: -6.31, longitude: 107.31);
      final overwriteController = LocationPickerController(location: overwrite);
      overwriteController.setAddress('Alamat manual');
      await overwriteController.locate();
      expect(overwriteController.address, 'Alamat baru');
    },
  );

  test('geocode usang diabaikan', () async {
    var firstStarted = false;
    var secondStarted = false;
    final service = _StaleLocationService(
      onReverse: (lat, lng) async {
        if (lat == -6.31) {
          firstStarted = true;
          await Future<void>.delayed(const Duration(milliseconds: 800));
          return 'Alamat lama';
        }
        secondStarted = true;
        return 'Alamat baru';
      },
    );
    final controller = LocationPickerController(location: service);
    controller.onMapMoved(-6.31, 107.31);
    await Future<void>.delayed(const Duration(milliseconds: 700));
    controller.onMapMoved(-6.32, 107.32);
    await Future<void>.delayed(const Duration(milliseconds: 100));
    await Future<void>.delayed(const Duration(milliseconds: 900));
    expect(firstStarted, isTrue);
    expect(secondStarted, isTrue);
    expect(controller.address, 'Alamat baru');
  });

  test('confirm ter-trim dan null', () {
    final controller = LocationPickerController(location: FakeLocationService())
      ..setAddress('  Jl. Contoh  ');
    expect(controller.confirm()?.address, 'Jl. Contoh');
    controller.setAddress('   ');
    expect(controller.confirm()?.address, isNull);
    controller.onMapMoved(40, 107);
    expect(controller.confirm(), isNull);
  });
}
