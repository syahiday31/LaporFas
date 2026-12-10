import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mobile/app/theme/warga_colors.dart';
import 'package:mobile/features/reports/data/services/location_service.dart';
import 'package:mobile/features/reports/domain/entities/location_selection.dart';
import 'package:mobile/features/reports/presentation/pages/location_picker_page.dart';
import 'package:mobile/features/reports/presentation/providers/location_picker_controller.dart';
import 'package:mobile/features/reports/domain/report_messages.dart';

class FakeLocationService implements LocationService {
  LocationPermissionState permission = LocationPermissionState.granted;
  LocationPermissionState requestedPermission = LocationPermissionState.granted;
  LocationFix? fix = const LocationFix(latitude: -6.3015, longitude: 107.3376);
  String? geocode = 'Jl. Raya Karawang Barat No. 12';

  @override
  Future<LocationPermissionState> checkPermission() async => permission;
  @override
  Future<LocationPermissionState> requestPermission() async =>
      requestedPermission;
  @override
  Future<LocationFix?> getCurrentPosition() async => fix;
  @override
  Future<String?> reverseGeocode(double lat, double lng) async => geocode;
  @override
  Future<void> openAppSettings() async {}
  @override
  Future<void> openLocationSettings() async {}
}

Widget stubMap(
  BuildContext context,
  LocationPickerController controller,
  LocationMapCallbacks callbacks,
) {
  return GestureDetector(
    key: const Key('stub-map'),
    onPanUpdate: (_) => callbacks.onMoved(-6.31, 107.31),
    child: Container(color: WargaColors.surfaceMuted),
  );
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('GPS berhasil menampilkan alamat dan konfirmasi', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: LocationPickerPage(
          location: FakeLocationService(),
          mapBuilder: stubMap,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Pilih Lokasi'), findsOneWidget);
    expect(find.text('Alamat'), findsOneWidget);
    expect(find.text('-6.3015, 107.3376'), findsOneWidget);
    expect(find.text('Konfirmasi Lokasi'), findsOneWidget);
    expect(tester.getSize(find.byType(TextField)).width, greaterThan(500));
  });

  testWidgets('izin denied: Nanti banner, Izinkan locates', (tester) async {
    final service = FakeLocationService()
      ..permission = LocationPermissionState.denied;
    await tester.pumpWidget(
      MaterialApp(
        home: LocationPickerPage(location: service, mapBuilder: stubMap),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('LaporFas membutuhkan lokasi untuk menandai tempat kerusakan'),
      findsOneWidget,
    );
    await tester.tap(find.text('Nanti'));
    await tester.pumpAndSettle();
    expect(find.text(ReportMessages.locationUnavailable), findsOneWidget);
  });

  testWidgets('deniedForever menampilkan banner tanpa dialog', (tester) async {
    final service = FakeLocationService()
      ..permission = LocationPermissionState.deniedForever;
    await tester.pumpWidget(
      MaterialApp(
        home: LocationPickerPage(location: service, mapBuilder: stubMap),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(ReportMessages.locationUnavailable), findsOneWidget);
  });

  testWidgets('lokasi luar menonaktifkan konfirmasi', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: LocationPickerPage(
          location: FakeLocationService(),
          mapBuilder: (context, controller, callbacks) => ElevatedButton(
            key: const Key('outside'),
            onPressed: () => callbacks.onMoved(40, 107),
            child: const SizedBox.shrink(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('outside')));
    await tester.pumpAndSettle();
    expect(find.text(ReportMessages.outsideIndonesia), findsOneWidget);
  });

  testWidgets('konfirmasi mem-pop LocationSelection', (tester) async {
    LocationSelection? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () async {
              result = await Navigator.push<LocationSelection>(
                context,
                MaterialPageRoute(
                  builder: (_) => LocationPickerPage(
                    location: FakeLocationService(),
                    mapBuilder: stubMap,
                  ),
                ),
              );
            },
            child: const Text('Buka'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Buka'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Konfirmasi Lokasi'));
    await tester.pumpAndSettle();
    expect(result, isA<LocationSelection>());
  });
}
