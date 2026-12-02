import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mobile/app/theme/warga_colors.dart';
import 'package:mobile/features/reports/domain/entities/report_status.dart';
import 'package:mobile/features/reports/domain/report_timeline.dart';
import 'package:mobile/features/reports/presentation/widgets/progress_timeline.dart';

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await initializeDateFormatting('id_ID');
  });

  TimelineStep step(ReportStatus status, bool reached, bool current) {
    return TimelineStep(
      status: status,
      title: status.label,
      reached: reached,
      isCurrent: current,
    );
  }

  testWidgets('warna titik menunggu dan diproses', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ProgressTimeline(
            steps: [
              step(ReportStatus.menungguVerifikasi, true, true),
              step(ReportStatus.diproses, true, false),
              step(ReportStatus.selesai, false, false),
            ],
          ),
        ),
      ),
    );
    Container dot(int i) =>
        tester.widget<Container>(find.byKey(Key('timeline-dot-$i')));
    expect((dot(0).decoration as BoxDecoration).color, WargaColors.primary);
    expect((dot(1).decoration as BoxDecoration).color, WargaColors.primary);
    final completedLine = tester.widget<Container>(
      find.byKey(const Key('timeline-line-0')),
    );
    expect(completedLine.color, WargaColors.primary);
    final futureLine = tester.widget<Container>(
      find.byKey(const Key('timeline-line-1')),
    );
    expect(futureLine.color, WargaColors.divider);
  });

  testWidgets('warna titik diproses/selesai/ditolak', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ProgressTimeline(
            steps: [
              step(ReportStatus.menungguVerifikasi, true, false),
              step(ReportStatus.diproses, true, true),
              step(ReportStatus.selesai, false, false),
            ],
          ),
        ),
      ),
    );
    Container dot(int i) =>
        tester.widget<Container>(find.byKey(Key('timeline-dot-$i')));
    expect((dot(1).decoration as BoxDecoration).color, WargaColors.accent);
    expect((dot(2).decoration as BoxDecoration).color, const Color(0xFFE3E8F2));
  });

  testWidgets('titik ditolak dan selesai', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ProgressTimeline(
            steps: [
              step(ReportStatus.menungguVerifikasi, true, false),
              step(ReportStatus.ditolak, true, true),
            ],
          ),
        ),
      ),
    );
    Container dot(int i) =>
        tester.widget<Container>(find.byKey(Key('timeline-dot-$i')));
    expect((dot(0).decoration as BoxDecoration).color, WargaColors.primary);
    expect((dot(1).decoration as BoxDecoration).color, WargaColors.error);
  });
}
