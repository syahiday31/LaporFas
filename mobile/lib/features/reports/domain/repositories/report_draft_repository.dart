import '../entities/report_draft.dart';

abstract interface class ReportDraftRepository {
  Future<ReportDraft?> load();
  Future<void> save(ReportDraft draft);
  Future<void> clear({bool deletePhotoFiles = true});
}
