import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mobile/core/errors/network_exception.dart';
import 'package:mobile/features/reports/data/services/location_service.dart';
import 'package:mobile/features/reports/data/services/image_service.dart';
import 'package:mobile/features/reports/domain/entities/create_report_input.dart';
import 'package:mobile/features/reports/domain/entities/report_category.dart';
import 'package:mobile/features/reports/domain/entities/report_draft.dart';
import 'package:mobile/features/reports/domain/entities/report_status.dart';
import 'package:mobile/features/reports/domain/repositories/report_draft_repository.dart';
import 'package:mobile/features/reports/domain/repositories/report_repository.dart';
import 'package:mobile/features/reports/presentation/pages/create_report_page.dart';
import 'package:mobile/features/reports/domain/entities/report.dart';
import 'package:mobile/features/reports/reports_dependencies.dart';

class FakeReportRepository implements ReportRepository {
  Object? error;
  List<ReportCategory> categories = const [
    ReportCategory(id: '1', name: 'Jalan Berlubang'),
    ReportCategory(id: '2', name: 'Lampu Jalan Mati'),
    ReportCategory(id: '3', name: 'Drainase Tersumbat'),
    ReportCategory(id: '4', name: 'Rambu Rusak'),
    ReportCategory(id: '5', name: 'Fasilitas Taman'),
    ReportCategory(id: '6', name: 'Lainnya'),
  ];

  @override
  Future<List<ReportCategory>> getCategories() async {
    if (error != null) throw error!;
    return categories;
  }

  @override
  Future<PagedReports> getReports({ReportStatus? status, int page = 1}) async =>
      PagedReports(items: const [], currentPage: 1, lastPage: 1, total: 0);
  @override
  Future<Report> getReportDetail(String id) async => throw UnimplementedError();
  @override
  Future<Report> createReport(
    CreateReportInput input, {
    void Function(int sent, int total)? onProgress,
  }) async => throw UnimplementedError();
}

class FakeDraftRepository implements ReportDraftRepository {
  ReportDraft? draft;
  bool clearCalled = false;
  @override
  Future<ReportDraft?> load() async => draft;
  @override
  Future<void> save(ReportDraft draft) async {}
  @override
  Future<void> clear({bool deletePhotoFiles = true}) async {
    clearCalled = true;
  }
}

class FakeImageService extends ImageService {
  String? cameraPath;
  @override
  Future<String?> takePhoto() async => cameraPath;
  @override
  Future<List<String>> pickFromGallery({required int maxCount}) async => [];
  @override
  Future<void> discard(List<String> paths) async {}
  @override
  Future<String> processPhoto(String sourcePath) async => sourcePath;
}

ReportsDependencies deps({
  required FakeReportRepository reports,
  required FakeDraftRepository drafts,
  FakeImageService? images,
}) {
  return ReportsDependencies(
    reports: reports,
    drafts: drafts,
    location: LocationService(),
    images: images ?? FakeImageService(),
  );
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('kategori tampil dan Lanjut aktif setelah dipilih', (
    tester,
  ) async {
    final reports = FakeReportRepository();
    await tester.pumpWidget(
      MaterialApp(
        home: CreateReportPage(
          deps: deps(reports: reports, drafts: FakeDraftRepository()),
          onViewDetail: (_, _) {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Buat Laporan'), findsOneWidget);
    expect(find.text('Kategori'), findsOneWidget);
    expect(find.text('Foto'), findsOneWidget);
    expect(find.text('Lokasi'), findsOneWidget);
    expect(find.text('Deskripsi'), findsOneWidget);
    expect(find.text('Apa yang rusak?'), findsOneWidget);
    expect(find.text('Jalan Berlubang'), findsOneWidget);
    expect(find.byType(Image), findsNWidgets(4));

    final lanjut = find.widgetWithText(ElevatedButton, 'Lanjut');
    expect(tester.widget<ElevatedButton>(lanjut).onPressed, isNull);

    await tester.tap(find.text('Jalan Berlubang'));
    await tester.pump();
    expect(tester.widget<ElevatedButton>(lanjut).onPressed, isNotNull);
  });

  testWidgets('lanjut menampilkan langkah foto', (tester) async {
    final reports = FakeReportRepository();
    await tester.pumpWidget(
      MaterialApp(
        home: CreateReportPage(
          deps: deps(reports: reports, drafts: FakeDraftRepository()),
          onViewDetail: (_, _) {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Jalan Berlubang'));
    await tester.pump();
    await tester.tap(find.text('Lanjut'));
    await tester.pumpAndSettle();
    expect(find.text('Tambahkan foto'), findsOneWidget);
    expect(find.text('Minimal 1, maksimal 3 foto'), findsOneWidget);
    expect(find.text('0/3 foto'), findsOneWidget);
  });

  testWidgets('X tanpa isian langsung menutup', (tester) async {
    final navigatorKey = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigatorKey,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => CreateReportPage(
                  deps: deps(
                    reports: FakeReportRepository(),
                    drafts: FakeDraftRepository(),
                  ),
                  onViewDetail: (_, _) {},
                ),
              ),
            ),
            child: const Text('Buka'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Buka'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Tutup'));
    await tester.pumpAndSettle();
    expect(find.text('Buka'), findsOneWidget);
  });

  testWidgets('galat kategori menampilkan Coba Lagi', (tester) async {
    final reports = FakeReportRepository()..error = const NetworkException();
    await tester.pumpWidget(
      MaterialApp(
        home: CreateReportPage(
          deps: deps(reports: reports, drafts: FakeDraftRepository()),
          onViewDetail: (_, _) {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Kategori gagal dimuat. Periksa koneksi aplikasi ke backend.'),
      findsOneWidget,
    );
    expect(find.text('Coba Lagi'), findsOneWidget);
  });

  testWidgets('kategori kosong menampilkan petunjuk, bukan layar kosong', (
    tester,
  ) async {
    final reports = FakeReportRepository()..categories = const [];
    await tester.pumpWidget(
      MaterialApp(
        home: CreateReportPage(
          deps: deps(reports: reports, drafts: FakeDraftRepository()),
          onViewDetail: (_, _) {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Kategori belum tersedia. Pastikan kategori sudah ditambahkan di backend.',
      ),
      findsOneWidget,
    );
    final lanjut = find.widgetWithText(ElevatedButton, 'Lanjut');
    expect(tester.widget<ElevatedButton>(lanjut).onPressed, isNull);

    reports.categories = const [
      ReportCategory(id: '1', name: 'Jalan Berlubang'),
    ];
    await tester.tap(find.text('Coba Lagi'));
    await tester.pumpAndSettle();

    expect(find.text('Jalan Berlubang'), findsOneWidget);
  });
}
