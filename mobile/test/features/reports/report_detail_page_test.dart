import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mobile/core/errors/api_exception.dart';
import 'package:mobile/core/errors/network_exception.dart';
import 'package:mobile/features/reports/data/services/location_service.dart';
import 'package:mobile/features/reports/data/services/image_service.dart';
import 'package:mobile/features/reports/domain/entities/create_report_input.dart';
import 'package:mobile/features/reports/domain/entities/report.dart';
import 'package:mobile/features/reports/domain/entities/report_category.dart';
import 'package:mobile/features/reports/domain/entities/report_status.dart';
import 'package:mobile/features/reports/domain/report_messages.dart';
import 'package:mobile/features/reports/domain/repositories/report_repository.dart';
import 'package:mobile/features/reports/domain/repositories/report_draft_repository.dart';
import 'package:mobile/features/reports/domain/entities/report_draft.dart';
import 'package:mobile/features/reports/presentation/pages/report_detail_page.dart';
import 'package:mobile/features/reports/reports_dependencies.dart';

class _Draft implements ReportDraftRepository {
  @override
  Future<void> clear({bool deletePhotoFiles = true}) async {}
  @override
  Future<ReportDraft?> load() async => null;
  @override
  Future<void> save(ReportDraft draft) async {}
}

class FakeDetailRepository implements ReportRepository {
  Report? detail;
  Object? error;
  int calls = 0;

  @override
  Future<Report> getReportDetail(String id) async {
    calls++;
    if (error != null) throw error!;
    return detail!;
  }

  @override
  Future<List<ReportCategory>> getCategories() async => [];
  @override
  Future<PagedReports> getReports({ReportStatus? status, int page = 1}) async =>
      PagedReports(items: const [], currentPage: 1, lastPage: 1, total: 0);
  @override
  Future<Report> createReport(
    CreateReportInput input, {
    void Function(int sent, int total)? onProgress,
  }) async => throw UnimplementedError();
}

Report report({
  ReportStatus status = ReportStatus.menungguVerifikasi,
  List<StatusHistoryEntry> history = const [],
  String? rejectionReason,
  String? completionNote,
  List<ReportPhoto> photos = const [],
  List<ReportPhoto> completionPhotos = const [],
  String? thumbnailUrl,
}) {
  return Report(
    id: '1',
    description: 'Lubang sedalam sekitar 20 cm di depan sekolah',
    address: 'Jl. Raya Karawang Barat No. 12',
    latitude: -6.3015,
    longitude: 107.3376,
    status: status,
    category: const ReportCategory(id: '1', name: 'Jalan Berlubang'),
    createdAt: DateTime(2026, 11, 12, 10),
    updatedAt: DateTime(2026, 11, 12, 14, 30),
    photosCount: photos.length,
    thumbnailUrl: thumbnailUrl,
    photos: photos,
    completionPhotos: completionPhotos,
    statusHistory: history,
    rejectionReason: rejectionReason,
    completionNote: completionNote,
  );
}

StatusHistoryEntry history(ReportStatus status, DateTime time, String? note) {
  return StatusHistoryEntry(
    id: '${status.name}-${time.microsecondsSinceEpoch}',
    oldStatus: null,
    newStatus: status,
    note: note,
    createdAt: time,
  );
}

ReportsDependencies deps(FakeDetailRepository repository) {
  return ReportsDependencies(
    reports: repository,
    drafts: _Draft(),
    location: LocationService(),
    images: ImageService(),
  );
}

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await initializeDateFormatting('id_ID');
  });

  testWidgets('menunggu verifikasi detail', (tester) async {
    final initial = report(
      history: [
        history(
          ReportStatus.menungguVerifikasi,
          DateTime(2026, 11, 12, 14, 30),
          'Laporan diterima sistem',
        ),
      ],
    );
    final repository = FakeDetailRepository()..detail = initial;
    await tester.pumpWidget(
      MaterialApp(
        home: ReportDetailPage(
          key: const ValueKey('rejected'),
          deps: deps(repository),
          report: initial,
          onCreateReport: () {},
          miniMapBuilder: (_, _) => const SizedBox(height: 140),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Menunggu Verifikasi'), findsWidgets);
    expect(find.text('Diperbarui 12 November 2026, 14.30'), findsOneWidget);
    expect(find.text('Jalan Berlubang'), findsOneWidget);
    expect(find.text('Jl. Raya Karawang Barat No. 12'), findsOneWidget);
    expect(find.text('Progress Laporan'), findsOneWidget);
    expect(find.text('Laporan Ditolak'), findsNothing);
    expect(find.text('Hasil Penanganan'), findsNothing);
  });

  testWidgets('detail memakai thumbnail jika daftar foto detail kosong', (
    tester,
  ) async {
    final initial = report(
      thumbnailUrl: 'http://localhost:8000/storage/reports/1/photo.jpg',
      history: [
        history(
          ReportStatus.menungguVerifikasi,
          DateTime(2026, 11, 12, 14, 30),
          'Laporan diterima sistem',
        ),
      ],
    );
    final repository = FakeDetailRepository()..detail = initial;
    await tester.pumpWidget(
      MaterialApp(
        home: ReportDetailPage(
          deps: deps(repository),
          report: initial,
          onCreateReport: () {},
          miniMapBuilder: (_, _) => const SizedBox(height: 140),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(Image), findsOneWidget);
  });

  testWidgets('sedang dikerjakan dan ditolak', (tester) async {
    final progress = report(
      status: ReportStatus.diproses,
      history: [
        history(ReportStatus.menungguVerifikasi, DateTime(2026, 11, 12), null),
        history(
          ReportStatus.diproses,
          DateTime(2026, 11, 12, 15),
          'Petugas sedang menuju lokasi',
        ),
      ],
    );
    final repository = FakeDetailRepository()..detail = progress;
    await tester.pumpWidget(
      MaterialApp(
        home: ReportDetailPage(
          deps: deps(repository),
          report: progress,
          onCreateReport: () {},
          miniMapBuilder: (_, _) => const SizedBox(height: 140),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Sedang Dikerjakan'), findsWidgets);
    expect(find.text('Petugas sedang menuju lokasi'), findsOneWidget);
    expect(find.text('Selesai'), findsWidgets);

    var created = false;
    final rejected = report(
      status: ReportStatus.ditolak,
      rejectionReason: 'Lokasi tidak termasuk fasilitas umum.',
      history: [
        history(ReportStatus.menungguVerifikasi, DateTime(2026, 11, 12), null),
        history(
          ReportStatus.ditolak,
          DateTime(2026, 11, 12, 15),
          'Lokasi tidak termasuk fasilitas umum.',
        ),
      ],
    );
    repository.detail = rejected;
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    await tester.pumpWidget(
      MaterialApp(
        home: ReportDetailPage(
          key: const ValueKey('rejected-detail'),
          deps: deps(repository),
          report: rejected,
          onCreateReport: () => created = true,
          miniMapBuilder: (_, _) => const SizedBox(height: 140),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Laporan Ditolak'), findsOneWidget);
    await tester.ensureVisible(find.text('Buat Laporan Baru'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Buat Laporan Baru'));
    await tester.pump();
    expect(created, isTrue);
  });

  testWidgets('selesai menampilkan hasil penanganan', (tester) async {
    final completed = report(
      status: ReportStatus.selesai,
      completionNote: 'Jalan sudah diperbaiki.',
      history: [
        history(ReportStatus.menungguVerifikasi, DateTime(2026, 11, 12), null),
        history(ReportStatus.diproses, DateTime(2026, 11, 12, 13), null),
        history(ReportStatus.selesai, DateTime(2026, 11, 12, 15), null),
      ],
      completionPhotos: [
        const ReportPhoto(id: 'p', url: 'https://example.com/p.jpg'),
      ],
    );
    final repository = FakeDetailRepository()..detail = completed;
    await tester.pumpWidget(
      MaterialApp(
        home: ReportDetailPage(
          deps: deps(repository),
          report: completed,
          onCreateReport: () {},
          miniMapBuilder: (_, _) => const SizedBox(height: 140),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Hasil Penanganan'), findsOneWidget);
    expect(find.text('Jalan sudah diperbaiki.'), findsOneWidget);
  });

  testWidgets('loading, galat, dan initial detail', (tester) async {
    final network = FakeDetailRepository()..error = const NetworkException();
    await tester.pumpWidget(
      MaterialApp(
        home: ReportDetailPage(
          deps: deps(network),
          report: report(),
          onCreateReport: () {},
          miniMapBuilder: (_, _) => const SizedBox(height: 140),
        ),
      ),
    );
    await tester.pump();
    await tester.pumpAndSettle();
    expect(find.text(ReportMessages.loadFailed), findsOneWidget);

    final api = FakeDetailRepository()
      ..error = const ApiException(
        message: 'Laporan tidak ditemukan.',
        statusCode: 404,
      );
    await tester.pumpWidget(
      MaterialApp(
        home: ReportDetailPage(
          key: const ValueKey('api404'),
          deps: deps(api),
          report: report(),
          onCreateReport: () {},
          miniMapBuilder: (_, _) => const SizedBox(height: 140),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.pump();
    expect(find.text('Laporan tidak ditemukan.'), findsOneWidget);
  });
}
