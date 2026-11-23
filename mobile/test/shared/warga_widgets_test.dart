import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:mobile/features/reports/domain/entities/report_status.dart';
import 'package:mobile/shared/widgets/status_chip.dart';
import 'package:mobile/shared/widgets/warga_app_bar.dart';
import 'package:mobile/shared/widgets/warga_bottom_nav.dart';
import 'package:mobile/shared/widgets/warga_buttons.dart';

void main() {
  // Mencegah google_fonts melakukan HTTP fetch saat test.
  GoogleFonts.config.allowRuntimeFetching = false;

  // --- a. StatusChip ---

  group('StatusChip', () {
    testWidgets('menampilkan label dan ikon yang benar untuk tiap status', (
      tester,
    ) async {
      for (final status in ReportStatus.values) {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(body: StatusChip(status: status)),
          ),
        );

        expect(find.text(status.label), findsOneWidget);
      }
    });

    testWidgets('label spesifik tampil dengan benar', (tester) async {
      // Pastikan label persis sesuai spec
      final expectedLabels = {
        ReportStatus.menungguVerifikasi: 'Menunggu Verifikasi',
        ReportStatus.diproses: 'Sedang Dikerjakan',
        ReportStatus.selesai: 'Selesai',
        ReportStatus.ditolak: 'Ditolak',
      };

      for (final entry in expectedLabels.entries) {
        expect(entry.key.label, entry.value);
      }
    });

    testWidgets('ikon yang benar tampil per status', (tester) async {
      final expectedIcons = {
        ReportStatus.menungguVerifikasi: Icons.schedule_rounded,
        ReportStatus.diproses: Icons.build_rounded,
        ReportStatus.ditolak: Icons.cancel_outlined,
        ReportStatus.selesai: Icons.check_circle_outline_rounded,
      };

      for (final entry in expectedIcons.entries) {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(body: StatusChip(status: entry.key)),
          ),
        );

        final iconWidget = tester.widget<Icon>(find.byIcon(entry.value));
        expect(iconWidget.icon, entry.value);
      }
    });

    testWidgets('small height = 28, large height = 40', (tester) async {
      // Small
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatusChip(
              status: ReportStatus.menungguVerifikasi,
              size: StatusChipSize.small,
            ),
          ),
        ),
      );

      final smallChipSize = tester.getSize(find.byType(Container).first);
      expect(smallChipSize.height, 28.0);

      // Large
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatusChip(
              status: ReportStatus.menungguVerifikasi,
              size: StatusChipSize.large,
            ),
          ),
        ),
      );

      final chipSize = tester.getSize(find.byType(Container).first);
      expect(chipSize.height, 40.0);
    });
  });

  // --- b. ReportStatus.fromApi ---

  group('ReportStatus.fromApi', () {
    test("'diproses' → diproses", () {
      expect(ReportStatus.fromApi('diproses'), ReportStatus.diproses);
    });

    test("'abc' → menungguVerifikasi (default)", () {
      expect(ReportStatus.fromApi('abc'), ReportStatus.menungguVerifikasi);
    });

    test('null → menungguVerifikasi (default)', () {
      expect(ReportStatus.fromApi(null), ReportStatus.menungguVerifikasi);
    });
  });

  // --- c. WargaBottomNav ---

  group('WargaBottomNav', () {
    testWidgets('menampilkan 3 label', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            bottomNavigationBar: WargaBottomNav(currentIndex: 0, onTap: (_) {}),
          ),
        ),
      );

      expect(find.text('Laporan Saya'), findsOneWidget);
      expect(find.text('Buat Laporan'), findsOneWidget);
      expect(find.text('Profil'), findsOneWidget);
    });

    testWidgets('ketuk "Buat Laporan" memanggil onTap(1)', (tester) async {
      int? tappedIndex;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            bottomNavigationBar: WargaBottomNav(
              currentIndex: 0,
              onTap: (i) => tappedIndex = i,
            ),
          ),
        ),
      );

      await tester.tap(find.text('Buat Laporan'));
      expect(tappedIndex, 1);
    });
  });

  // --- d. WargaAppBar ---

  group('WargaAppBar', () {
    testWidgets('judul tampil', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(appBar: WargaAppBar(title: 'Laporan Saya')),
        ),
      );

      expect(find.text('Laporan Saya'), findsOneWidget);
    });

    testWidgets('ketuk tombol kembali memanggil onBack', (tester) async {
      bool backCalled = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            appBar: WargaAppBar(
              title: 'Detail',
              onBack: () => backCalled = true,
            ),
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      expect(backCalled, true);
    });
  });

  // --- e. WargaPrimaryButton ---

  group('WargaPrimaryButton', () {
    testWidgets('saat loading, onPressed tidak terpanggil', (tester) async {
      bool pressed = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WargaPrimaryButton(
              label: 'Kirim',
              onPressed: () => pressed = true,
              loading: true,
            ),
          ),
        ),
      );

      await tester.tap(find.byType(WargaPrimaryButton));
      expect(pressed, false);

      // Pastikan indicator tampil
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });
  });
}
