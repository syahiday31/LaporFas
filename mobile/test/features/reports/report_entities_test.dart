import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/reports/domain/entities/report.dart';
import 'package:mobile/features/reports/domain/entities/report_draft.dart';
import 'package:mobile/features/reports/domain/entities/report_status.dart';

void main() {
  Map<String, dynamic> reportJson() => {
    'id': 'report-1',
    'description': 'Lubang di jalan',
    'address': 'Jl. Contoh',
    'latitude': '-6.3064000',
    'longitude': '107.3122000',
    'status': 'diproses',
    'status_label': 'Sedang Dikerjakan',
    'created_at': '2026-11-20T10:00:00Z',
    'updated_at': '2026-11-20T11:00:00Z',
    'category': {'id': 'cat-1', 'name': 'Jalan Rusak'},
    'photos_count': '2',
    'thumbnail_url': 'https://example.com/thumb.jpg',
  };

  test('Report list mode and numeric parsing', () {
    final report = Report.fromJson(reportJson());
    expect(report.latitude, -6.3064);
    expect(report.longitude, 107.3122);
    expect(report.status, ReportStatus.diproses);
    expect(report.status.label, 'Sedang Dikerjakan');
    expect(report.photos, isEmpty);
  });

  test('Report detail mode', () {
    final json = reportJson()
      ..['latitude'] = -6.3064
      ..['photos'] = [
        {'id': 'p1', 'url': 'https://example.com/1.jpg', 'caption': null},
      ]
      ..['completion_photos'] = []
      ..['status_history'] = [
        {
          'id': 'h1',
          'old_status': null,
          'new_status': 'diproses',
          'new_status_label': 'Sedang Dikerjakan',
          'note': 'Sedang ditangani',
          'created_at': '2026-11-20T10:30:00Z',
          'changed_by_name': 'Petugas',
        },
      ];
    final report = Report.fromJson(json);
    expect(report.photos, hasLength(1));
    expect(report.statusHistory, hasLength(1));
  });

  test('PagedReports hasMore', () {
    final paged = PagedReports.fromJson({
      'data': [reportJson()],
      'meta': {'current_page': 1, 'last_page': 3, 'total': 50},
    });
    expect(paged.hasMore, isTrue);
  });

  test('ReportDraft round-trip and isEmpty', () {
    final draft = ReportDraft(
      categoryId: 'cat-1',
      categoryName: 'Jalan Rusak',
      photoPaths: ['/tmp/a.jpg'],
      latitude: -6.3,
      longitude: 107.3,
      address: 'Jl. Contoh',
      description: 'Lubang jalan',
      updatedAt: DateTime.utc(2026, 11, 20),
    );
    final restored = ReportDraft.fromJson(draft.toJson());
    expect(restored.categoryId, draft.categoryId);
    expect(restored.photoPaths, draft.photoPaths);
    expect(restored.description, draft.description);

    expect(ReportDraft(updatedAt: DateTime.utc(2026, 11, 20)).isEmpty, isTrue);
  });
}
