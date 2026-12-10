import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mobile/features/reports/domain/entities/create_report_input.dart';
import 'package:mobile/features/reports/domain/entities/report.dart';
import 'package:mobile/features/reports/domain/entities/report_category.dart';
import 'package:mobile/features/reports/domain/entities/report_status.dart';
import 'package:mobile/features/reports/data/services/image_service.dart';
import 'package:mobile/features/reports/domain/entities/report_draft.dart';
import 'package:mobile/features/reports/domain/repositories/report_draft_repository.dart';
import 'package:mobile/features/reports/domain/repositories/report_repository.dart';
import 'package:mobile/features/reports/presentation/providers/create_report_controller.dart';
import 'package:mobile/features/reports/presentation/widgets/description_step.dart';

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

  testWidgets('deskripsi validasi dan penghitung', (tester) async {
    final controller = CreateReportController(
      reports: _Reports(),
      drafts: _Draft(),
      images: ImageService(),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: DescriptionStep(controller: controller)),
      ),
    );
    expect(find.text('Ceritakan kerusakannya'), findsOneWidget);
    expect(
      find.text('Jelaskan kondisi dan dampaknya (10 sampai 500 karakter)'),
      findsOneWidget,
    );
    expect(find.text('Minimal 10 karakter'), findsOneWidget);
    expect(find.text('0/500'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'abc');
    await tester.pump();
    expect(find.text('Deskripsi minimal 10 karakter'), findsOneWidget);
    expect(find.text('3/500'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'abcdefghij');
    await tester.pump();
    expect(find.text('Minimal 10 karakter'), findsOneWidget);
    expect(find.text('10/500'), findsOneWidget);
  });

  testWidgets('teks awal dari controller', (tester) async {
    final controller = CreateReportController(
      reports: _Reports(),
      drafts: _Draft(),
      images: ImageService(),
    )..setDescription('Deskripsi awal');
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: DescriptionStep(controller: controller)),
      ),
    );
    expect(find.text('Deskripsi awal'), findsOneWidget);
  });
}
