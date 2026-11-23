import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/network/api_client.dart';
import 'data/datasources/report_remote_data_source.dart';
import 'data/repositories/report_draft_repository_impl.dart';
import 'data/repositories/report_repository_impl.dart';
import 'data/services/image_service.dart';
import 'data/services/location_service.dart';
import 'domain/repositories/report_draft_repository.dart';
import 'domain/repositories/report_repository.dart';

class ReportsDependencies {
  @visibleForTesting
  const ReportsDependencies.visibleForTesting({
    required this.reports,
    required this.drafts,
    required this.location,
    required this.images,
  });
  final ReportRepository reports;
  final ReportDraftRepository drafts;
  final LocationService location;
  final ImageService images;

  const ReportsDependencies({
    required this.reports,
    required this.drafts,
    required this.location,
    required this.images,
  });

  static Future<ReportsDependencies> create({
    required ApiClient apiClient,
    required String userId,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final remote = ReportRemoteDataSource(apiClient);
    return ReportsDependencies(
      reports: ReportRepositoryImpl(remote),
      drafts: ReportDraftRepositoryImpl(prefs: prefs, userId: userId),
      location: LocationService(),
      images: ImageService(),
    );
  }
}
