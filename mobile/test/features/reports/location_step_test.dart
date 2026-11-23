import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mobile/features/reports/data/services/image_service.dart';
import 'package:mobile/features/reports/domain/entities/location_selection.dart';
import 'package:mobile/features/reports/domain/entities/report_draft.dart';
import 'package:mobile/features/reports/domain/entities/report_category.dart';
import 'package:mobile/features/reports/domain/entities/report.dart';
import 'package:mobile/features/reports/domain/entities/create_report_input.dart';
import 'package:mobile/features/reports/domain/entities/report_status.dart';
import 'package:mobile/features/reports/domain/repositories/report_draft_repository.dart';
import 'package:mobile/features/reports/domain/repositories/report_repository.dart';
import 'package:mobile/features/reports/presentation/providers/create_report_controller.dart';
import 'package:mobile/features/reports/presentation/widgets/location_step.dart';

class FakeDraft implements ReportDraftRepository {
  @override
  Future<void> clear({bool deletePhotoFiles = true}) async {}
  @override
  Future<ReportDraft?> load() async => null;
  @override
  Future<void> save(ReportDraft draft) async {}
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('belum ada lokasi', (tester) async {
    var picked = false;
    final controller = CreateReportController(
      reports: _FakeReports(),
      drafts: FakeDraft(),
      images: ImageService(),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: LocationStep(
            controller: controller,
            onPick: () async => picked = true,
            miniMapBuilder: (_, _) => const SizedBox(height: 140),
          ),
        ),
      ),
    );
    expect(find.text('Di mana lokasinya?'), findsOneWidget);
    expect(find.text('Tentukan lokasi kerusakan'), findsOneWidget);
    await tester.tap(find.text('Pilih di Peta'));
    await tester.pump();
    expect(picked, isTrue);
  });

  testWidgets('lokasi dengan alamat dan null address', (tester) async {
    final controller = CreateReportController(
      reports: _FakeReports(),
      drafts: FakeDraft(),
      images: ImageService(),
    );
    controller.setLocation(
      const LocationSelection(
        latitude: -6.31,
        longitude: 107.31,
        address: 'Alamat laporan',
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: LocationStep(
            controller: controller,
            onPick: () async {},
            miniMapBuilder: (_, _) => const SizedBox(height: 140),
          ),
        ),
      ),
    );
    expect(find.text('Alamat laporan'), findsOneWidget);
    expect(find.text('Ubah lokasi'), findsOneWidget);
    expect(find.text('Pilih di Peta'), findsNothing);

    controller.clearLocation();
  });
}

class _FakeReports implements ReportRepository {
  @override
  Future<List<ReportCategory>> getCategories() async => [];
  @override
  Future<Report> createReport(
    CreateReportInput input, {
    void Function(int sent, int total)? onProgress,
  }) async => throw UnimplementedError();
  @override
  Future<Report> getReportDetail(String id) async => throw UnimplementedError();
  @override
  Future<PagedReports> getReports({ReportStatus? status, int page = 1}) async =>
      throw UnimplementedError();
}
