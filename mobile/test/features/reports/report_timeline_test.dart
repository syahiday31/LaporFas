import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/reports/domain/entities/report.dart';
import 'package:mobile/features/reports/domain/entities/report_category.dart';
import 'package:mobile/features/reports/domain/entities/report_status.dart';
import 'package:mobile/features/reports/domain/report_timeline.dart';

Report reportWith({
  required ReportStatus status,
  List<StatusHistoryEntry> history = const [],
  String? rejectionReason,
  DateTime? createdAt,
}) {
  return Report(
    id: 'report',
    description: 'Deskripsi',
    latitude: -6.31,
    longitude: 107.31,
    status: status,
    category: const ReportCategory(id: 'cat', name: 'Jalan Berlubang'),
    createdAt: createdAt ?? DateTime(2026, 11, 20),
    updatedAt: DateTime(2026, 11, 21),
    photosCount: 0,
    statusHistory: history,
    rejectionReason: rejectionReason,
  );
}

StatusHistoryEntry history(ReportStatus status, DateTime time, String? note) {
  return StatusHistoryEntry(
    id: '${status.name}_${time.microsecondsSinceEpoch}',
    oldStatus: null,
    newStatus: status,
    note: note,
    createdAt: time,
  );
}

void main() {
  test('menunggu verifikasi timeline', () {
    final time = DateTime(2026, 11, 20, 10);
    final report = reportWith(
      status: ReportStatus.menungguVerifikasi,
      history: [history(ReportStatus.menungguVerifikasi, time, 'Diterima')],
    );
    final timeline = buildTimeline(report);
    expect(timeline, hasLength(3));
    expect(timeline[0].reached, isTrue);
    expect(timeline[0].isCurrent, isTrue);
    expect(timeline[0].time, time);
    expect(timeline[0].note, 'Diterima');
    expect(timeline[1].reached, isFalse);
    expect(timeline[2].reached, isFalse);
  });

  test('diproses timeline', () {
    final report = reportWith(
      status: ReportStatus.diproses,
      history: [
        history(
          ReportStatus.menungguVerifikasi,
          DateTime(2026, 11, 20),
          'Laporan dikirim',
        ),
        history(
          ReportStatus.diproses,
          DateTime(2026, 11, 21),
          'Petugas sedang menuju lokasi.',
        ),
      ],
    );
    final timeline = buildTimeline(report);
    expect(timeline[0].reached, isTrue);
    expect(timeline[1].reached, isTrue);
    expect(timeline[1].isCurrent, isTrue);
    expect(timeline[1].note, 'Petugas sedang menuju lokasi.');
    expect(timeline[2].reached, isFalse);
  });

  test('selesai timeline', () {
    final report = reportWith(
      status: ReportStatus.selesai,
      history: [
        history(ReportStatus.menungguVerifikasi, DateTime(2026, 11, 20), null),
        history(ReportStatus.diproses, DateTime(2026, 11, 21), null),
        history(ReportStatus.selesai, DateTime(2026, 11, 22), null),
      ],
    );
    final timeline = buildTimeline(report);
    expect(timeline.every((step) => step.reached), isTrue);
    expect(timeline[2].isCurrent, isTrue);
  });

  test('ditolak langsung dan setelah diproses', () {
    final direct = reportWith(
      status: ReportStatus.ditolak,
      history: [
        history(ReportStatus.menungguVerifikasi, DateTime(2026, 11, 20), null),
        history(
          ReportStatus.ditolak,
          DateTime(2026, 11, 21),
          'Lokasi tidak termasuk fasilitas umum.',
        ),
      ],
    );
    final directTimeline = buildTimeline(direct);
    expect(directTimeline, hasLength(2));
    expect(directTimeline.last.status, ReportStatus.ditolak);
    expect(directTimeline.last.isCurrent, isTrue);
    expect(directTimeline.last.note, 'Lokasi tidak termasuk fasilitas umum.');

    final processed = reportWith(
      status: ReportStatus.ditolak,
      history: [
        history(ReportStatus.menungguVerifikasi, DateTime(2026, 11, 20), null),
        history(ReportStatus.diproses, DateTime(2026, 11, 21), null),
        history(
          ReportStatus.ditolak,
          DateTime(2026, 11, 22),
          'Alasan penolakan',
        ),
      ],
    );
    expect(buildTimeline(processed), hasLength(3));
  });

  test('riwayat kosong dan entri duplikat memakai terbaru', () {
    final created = DateTime(2026, 11, 19);
    final empty = reportWith(
      status: ReportStatus.menungguVerifikasi,
      createdAt: created,
    );
    expect(buildTimeline(empty)[0].time, created);

    final first = history(
      ReportStatus.diproses,
      DateTime(2026, 11, 20),
      'lama',
    );
    final second = history(
      ReportStatus.diproses,
      DateTime(2026, 11, 21),
      'terbaru',
    );
    final duplicate = reportWith(
      status: ReportStatus.diproses,
      history: [first, second],
    );
    expect(buildTimeline(duplicate)[1].note, 'terbaru');
  });
}
