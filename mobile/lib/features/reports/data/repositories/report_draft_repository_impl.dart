import 'dart:convert';
import 'dart:io';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/report_draft.dart';
import '../../domain/repositories/report_draft_repository.dart';

class ReportDraftRepositoryImpl implements ReportDraftRepository {
  ReportDraftRepositoryImpl({required this.prefs, required String userId})
    : _key = 'laporfas_report_draft_v1_$userId';

  final SharedPreferences prefs;
  final String _key;

  @override
  Future<ReportDraft?> load() async {
    final raw = prefs.getString(_key);
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) {
        await prefs.remove(_key);
        return null;
      }
      var draft = ReportDraft.fromJson(Map<String, dynamic>.from(decoded));
      final existingPaths = <String>[];
      for (final path in draft.photoPaths) {
        if (await File(path).exists()) existingPaths.add(path);
      }
      if (existingPaths.length != draft.photoPaths.length) {
        draft = draft.copyWith(photoPaths: existingPaths);
        await prefs.setString(_key, jsonEncode(draft.toJson()));
      }
      return draft;
    } catch (_) {
      await prefs.remove(_key);
      return null;
    }
  }

  @override
  Future<void> save(ReportDraft draft) async {
    if (draft.isEmpty) {
      await clear(deletePhotoFiles: true);
      return;
    }
    await prefs.setString(_key, jsonEncode(draft.toJson()));
  }

  @override
  Future<void> clear({bool deletePhotoFiles = true}) async {
    final raw = prefs.getString(_key);
    await prefs.remove(_key);
    if (!deletePhotoFiles || raw == null) return;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return;
      final draft = ReportDraft.fromJson(Map<String, dynamic>.from(decoded));
      for (final path in draft.photoPaths) {
        try {
          await File(path).delete();
        } catch (_) {}
      }
    } catch (_) {}
  }
}
