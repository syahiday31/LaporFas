import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mobile/core/errors/network_exception.dart';
import 'package:mobile/features/reports/domain/entities/create_report_input.dart';
import 'package:mobile/features/reports/domain/entities/report.dart';
import 'package:mobile/features/reports/domain/entities/report_category.dart';
import 'package:mobile/features/reports/domain/entities/report_status.dart';
import 'package:mobile/features/reports/domain/report_messages.dart';
import 'package:mobile/features/reports/domain/repositories/report_repository.dart';
import 'package:mobile/features/reports/presentation/pages/my_reports_page.dart';
import 'package:mobile/features/reports/presentation/providers/my_reports_controller.dart';

class FakeReportRepository implements ReportRepository {
  PagedReports result = PagedReports(
    items: const [],
    currentPage: 1,
    lastPage: 1,
    total: 0,
  );
  Object? error;
  ReportStatus? lastStatus;

  @override
  Future<PagedReports> getReports({ReportStatus? status, int page = 1}) async {
    lastStatus = status;
    if (error != null) throw error!;
    return result;
  }

  @override
  Future<List<ReportCategory>> getCategories() async => [];
  @override
  Future<Report> getReportDetail(String id) async => throw UnimplementedError();
  @override
  Future<Report> createReport(
    CreateReportInput input, {
    void Function(int sent, int total)? onProgress,
  }) async => throw UnimplementedError();
}

Report report(String id, String category, ReportStatus status) {
  return Report(
    id: id,
    description: 'Deskripsi laporan',
    address: 'Jl. Ahmad Yani',
    latitude: -6.3,
    longitude: 107.3,
    status: status,
    category: ReportCategory(id: id, name: category),
    createdAt: DateTime(2026, 11, 14),
    updatedAt: DateTime(2026, 11, 14),
    photosCount: 0,
  );
}

Widget app(Widget child) {
  return MaterialApp(home: Scaffold(body: child));
}

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await initializeDateFormatting('id_ID');
  });

  testWidgets('menampilkan empat kartu dan navigasi detail', (tester) async {
    final repository = FakeReportRepository()
      ..result = PagedReports(
        items: [
          report('1', 'Jalan Berlubang', ReportStatus.menungguVerifikasi),
          report('2', 'Lampu Jalan Mati', ReportStatus.diproses),
          report('3', 'Drainase Tersumbat', ReportStatus.selesai),
          report('4', 'Fasilitas Taman', ReportStatus.ditolak),
        ],
        currentPage: 1,
        lastPage: 1,
        total: 4,
      );
    final controller = MyReportsController(repository);
    await controller.load();
    Report? opened;
    await tester.pumpWidget(
      app(
        MyReportsPage(
          controller: controller,
          onOpenDetail: (value) => opened = value,
          onCreateReport: () {},
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Menunggu Verifikasi'), findsWidgets);
    expect(find.text('Sedang Dikerjakan'), findsWidgets);
    expect(find.text('Selesai'), findsWidgets);
    expect(find.text('Ditolak'), findsWidgets);

    // Pastikan susunan filter 2 chip di atas dan 3 chip di bawah tanpa scroll horizontal.
    final semuaY = tester.getTopLeft(find.text('Semua')).dy;
    final menungguY = tester.getTopLeft(find.text('Menunggu Verifikasi').first).dy;
    final diprosesY = tester.getTopLeft(find.text('Sedang Dikerjakan').first).dy;
    final selesaiY = tester.getTopLeft(find.text('Selesai').first).dy;
    final ditolakY = tester.getTopLeft(find.text('Ditolak').first).dy;
    expect(menungguY, semuaY);
    expect(diprosesY, greaterThan(semuaY));
    expect(selesaiY, diprosesY);
    expect(ditolakY, diprosesY);

    // Kartu tanpa foto menampilkan ilustrasi kategori (termasuk SVG Lampu Jalan Mati).
    expect(find.byType(SvgPicture), findsOneWidget);

    await tester.tap(find.text('Jalan Berlubang'));
    await tester.pump();
    expect(opened?.id, '1');
  });

  testWidgets('kartu kategori Lainnya menampilkan ikon titik tiga saat tanpa foto', (
    tester,
  ) async {
    final repository = FakeReportRepository()
      ..result = PagedReports(
        items: [report('5', 'Lainnya', ReportStatus.menungguVerifikasi)],
        currentPage: 1,
        lastPage: 1,
        total: 1,
      );
    final controller = MyReportsController(repository);
    await controller.load();

    await tester.pumpWidget(
      app(
        MyReportsPage(
          controller: controller,
          onOpenDetail: (_) {},
          onCreateReport: () {},
        ),
      ),
    );
    await tester.pump();

    expect(find.byIcon(Icons.more_horiz_rounded), findsOneWidget);
  });

  testWidgets('kosong menampilkan empty state', (tester) async {
    final repository = FakeReportRepository();
    final controller = MyReportsController(repository);
    await controller.load();
    var created = false;
    await tester.pumpWidget(
      app(
        MyReportsPage(
          controller: controller,
          onOpenDetail: (_) {},
          onCreateReport: () => created = true,
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Belum ada laporan'), findsOneWidget);
    expect(
      find.text('Laporkan kerusakan fasilitas di sekitarmu'),
      findsOneWidget,
    );
    await tester.tap(find.text('Buat Laporan').last);
    await tester.pump();
    expect(created, isTrue);
  });

  testWidgets('kosong karena filter', (tester) async {
    final repository = FakeReportRepository();
    final controller = MyReportsController(repository);
    controller.selectFilter(ReportStatus.selesai);
    await controller.load();
    await tester.pumpWidget(
      app(
        MyReportsPage(
          controller: controller,
          onOpenDetail: (_) {},
          onCreateReport: () {},
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Tidak ada laporan dengan status ini'), findsOneWidget);
    expect(find.text('Buat Laporan'), findsNothing);
  });

  testWidgets('galat menampilkan pesan dan retry', (tester) async {
    final repository = FakeReportRepository()..error = const NetworkException();
    final controller = MyReportsController(repository);
    await controller.load();
    await tester.pumpWidget(
      app(
        MyReportsPage(
          controller: controller,
          onOpenDetail: (_) {},
          onCreateReport: () {},
        ),
      ),
    );
    await tester.pump();
    expect(find.text(ReportMessages.loadFailed), findsOneWidget);
    expect(find.text('Coba Lagi'), findsOneWidget);
  });

  testWidgets('chip selesai memanggil status selesai', (tester) async {
    final repository = FakeReportRepository();
    final controller = MyReportsController(repository);
    await controller.load();
    await tester.pumpWidget(
      app(
        MyReportsPage(
          controller: controller,
          onOpenDetail: (_) {},
          onCreateReport: () {},
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('Selesai').last);
    await tester.pump();
    expect(repository.lastStatus, ReportStatus.selesai);
  });
}
