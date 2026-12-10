import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mobile/features/reports/data/services/image_service.dart';
import 'package:mobile/features/reports/domain/entities/create_report_input.dart';
import 'package:mobile/features/reports/domain/entities/location_selection.dart';
import 'package:mobile/features/reports/domain/entities/report.dart';
import 'package:mobile/features/reports/domain/entities/report_category.dart';
import 'package:mobile/features/reports/domain/entities/report_draft.dart';
import 'package:mobile/features/reports/domain/entities/report_status.dart';
import 'package:mobile/features/reports/domain/entities/submit_result.dart';
import 'package:mobile/features/reports/domain/report_messages.dart';
import 'package:mobile/features/reports/domain/repositories/report_draft_repository.dart';
import 'package:mobile/features/reports/domain/repositories/report_repository.dart';
import 'package:mobile/features/reports/presentation/providers/create_report_controller.dart';
import 'package:mobile/features/reports/presentation/widgets/summary_step.dart';
import 'package:mobile/features/reports/presentation/widgets/summary_section_card.dart';

class _Draft implements ReportDraftRepository {
  @override
  Future<void> clear({bool deletePhotoFiles = true}) async {}
  @override
  Future<ReportDraft?> load() async => null;
  @override
  Future<void> save(ReportDraft draft) async {}
}

class _Reports implements ReportRepository {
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
      PagedReports(items: const [], currentPage: 1, lastPage: 1, total: 0);
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('ringkasan valid menampilkan empat kartu', (tester) async {
    final controller = CreateReportController(
      reports: _Reports(),
      drafts: _Draft(),
      images: ImageService(),
    );
    controller.selectCategory(
      const ReportCategory(id: '1', name: 'Lampu Jalan Mati'),
    );
    controller.setLocation(
      const LocationSelection(
        latitude: -6.31,
        longitude: 107.31,
        address: 'Jl. Raya Karawang',
      ),
    );
    controller.setDescription('Lampu mati sudah sepekan dan gelap.');

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SummaryStep(
            controller: controller,
            miniMapBuilder: (lat, lng) => const SizedBox(height: 100),
          ),
        ),
      ),
    );

    expect(find.text('Periksa Laporanmu'), findsOneWidget);
    expect(find.text('Kategori'), findsOneWidget);
    expect(find.text('Foto'), findsOneWidget);
    expect(find.text('Lokasi'), findsOneWidget);
    expect(find.text('Deskripsi'), findsOneWidget);
    expect(find.text('Lampu Jalan Mati'), findsOneWidget);
    expect(find.text('Jl. Raya Karawang'), findsOneWidget);
    expect(find.text('Lampu mati sudah sepekan dan gelap.'), findsOneWidget);
    final firstCard = find.byType(SummarySectionCard).first;
    final cardTop = tester.getTopLeft(firstCard).dy;
    final titleTop = tester.getTopLeft(find.text('Kategori')).dy;
    expect(titleTop - cardTop, lessThanOrEqualTo(20));
  });

  testWidgets('foto kosong issue dan Ubah berfungsi', (tester) async {
    final controller = CreateReportController(
      reports: _Reports(),
      drafts: _Draft(),
      images: ImageService(),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SummaryStep(
            controller: controller,
            miniMapBuilder: (_, _) => const SizedBox(height: 100),
          ),
        ),
      ),
    );
    expect(find.text(ReportMessages.issueNoPhoto), findsOneWidget);
    await tester.tap(find.text('Ubah').at(1));
    await tester.pump();
    expect(controller.currentStep, ReportSection.photos.index);
  });
}
