import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mobile/features/reports/domain/entities/report.dart';
import 'package:mobile/features/reports/domain/entities/report_category.dart';
import 'package:mobile/features/reports/domain/entities/report_status.dart';
import 'package:mobile/features/reports/presentation/pages/report_success_page.dart';

Report sampleReport() => Report(
  id: '1',
  description: 'Lubang jalan',
  latitude: -6.31,
  longitude: 107.31,
  status: ReportStatus.menungguVerifikasi,
  category: const ReportCategory(id: '1', name: 'Jalan Berlubang'),
  createdAt: DateTime(2026, 11, 23),
  updatedAt: DateTime(2026, 11, 23),
  photosCount: 1,
);

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('tampilan dan lihat detail memanggil callback', (tester) async {
    final report = sampleReport();
    Report? opened;
    await tester.pumpWidget(
      MaterialApp(
        home: ReportSuccessPage(
          report: report,
          onViewDetail: (_, value) => opened = value,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Laporan Terkirim!'), findsOneWidget);
    expect(find.byKey(const Key('success-city-illustration')), findsOneWidget);
    expect(
      find.text('Laporanmu sedang menunggu verifikasi petugas.'),
      findsOneWidget,
    );
    expect(find.text('Menunggu Verifikasi'), findsOneWidget);
    expect(find.text('Lihat Detail Laporan'), findsOneWidget);
    expect(find.text('Kembali ke Laporan Saya'), findsOneWidget);

    await tester.tap(find.text('Lihat Detail Laporan'));
    await tester.pump();
    expect(opened?.id, report.id);
  });

  testWidgets('Kembali dan back sistem menuju route pertama', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => const _IntermediatePage(),
              ),
            ),
            child: const Text('Route pertama'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Route pertama'));
    await tester.pumpAndSettle();
    final intermediateContext = tester.element(find.byType(_IntermediatePage));
    Navigator.push(
      intermediateContext,
      MaterialPageRoute<void>(
        builder: (_) =>
            ReportSuccessPage(report: sampleReport(), onViewDetail: (_, _) {}),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Kembali ke Laporan Saya'));
    await tester.pumpAndSettle();
    expect(find.text('Route pertama'), findsOneWidget);

    await tester.tap(find.text('Route pertama'));
    await tester.pumpAndSettle();
    final contextAgain = tester.element(find.byType(_IntermediatePage));
    Navigator.push(
      contextAgain,
      MaterialPageRoute<void>(
        builder: (_) =>
            ReportSuccessPage(report: sampleReport(), onViewDetail: (_, _) {}),
      ),
    );
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Route pertama'), findsOneWidget);
  });
}

class _IntermediatePage extends StatelessWidget {
  const _IntermediatePage();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: SizedBox());
  }
}
