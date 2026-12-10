import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mobile/features/reports/data/repositories/report_draft_repository_impl.dart';
import 'package:mobile/features/reports/domain/entities/report_draft.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('save-load round trip', () async {
    final prefs = await SharedPreferences.getInstance();
    final repo = ReportDraftRepositoryImpl(prefs: prefs, userId: 'u1');
    final draft = ReportDraft(
      categoryId: 'cat-1',
      categoryName: 'Jalan Rusak',
      description: 'Lubang jalan',
      updatedAt: DateTime.utc(2026, 11, 20),
    );
    await repo.save(draft);
    final loaded = await repo.load();
    expect(loaded?.categoryId, 'cat-1');
    expect(loaded?.description, 'Lubang jalan');
  });

  test('empty draft clears key', () async {
    final prefs = await SharedPreferences.getInstance();
    final repo = ReportDraftRepositoryImpl(prefs: prefs, userId: 'u1');
    await repo.save(ReportDraft(updatedAt: DateTime.utc(2026, 11, 20)));
    expect(prefs.getKeys(), isEmpty);
  });

  test('corrupt JSON is removed', () async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('laporfas_report_draft_v1_u1', '{bad');
    final repo = ReportDraftRepositoryImpl(prefs: prefs, userId: 'u1');
    expect(await repo.load(), isNull);
    expect(prefs.containsKey('laporfas_report_draft_v1_u1'), isFalse);
  });

  test('drafts are isolated by user', () async {
    final prefs = await SharedPreferences.getInstance();
    final first = ReportDraftRepositoryImpl(prefs: prefs, userId: 'u1');
    final second = ReportDraftRepositoryImpl(prefs: prefs, userId: 'u2');
    await first.save(
      ReportDraft(description: 'Pertama', updatedAt: DateTime.now()),
    );
    await second.save(
      ReportDraft(description: 'Kedua', updatedAt: DateTime.now()),
    );
    expect((await first.load())?.description, 'Pertama');
    expect((await second.load())?.description, 'Kedua');
  });
}
