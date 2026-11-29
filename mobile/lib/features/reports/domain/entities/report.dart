import 'report_category.dart';
import 'report_status.dart';

class ReportPhoto {
  final String id;
  final String url;
  final String? caption;

  const ReportPhoto({required this.id, required this.url, this.caption});

  factory ReportPhoto.fromJson(Map<String, dynamic> json) {
    return ReportPhoto(
      id: json['id']?.toString() ?? '',
      url: json['url']?.toString() ?? '',
      caption: json['caption']?.toString(),
    );
  }
}

class StatusHistoryEntry {
  final String id;
  final ReportStatus? oldStatus;
  final ReportStatus newStatus;
  final String? note;
  final DateTime createdAt;
  final String? changedByName;

  const StatusHistoryEntry({
    required this.id,
    required this.oldStatus,
    required this.newStatus,
    required this.createdAt,
    this.note,
    this.changedByName,
  });

  factory StatusHistoryEntry.fromJson(Map<String, dynamic> json) {
    final parsed = DateTime.tryParse(json['created_at']?.toString() ?? '');
    return StatusHistoryEntry(
      id: json['id']?.toString() ?? '',
      oldStatus: json['old_status'] == null
          ? null
          : ReportStatus.fromApi(json['old_status']?.toString()),
      newStatus: ReportStatus.fromApi(json['new_status']?.toString()),
      note: json['note']?.toString(),
      createdAt: (parsed ?? DateTime.fromMillisecondsSinceEpoch(0)).toLocal(),
      changedByName: json['changed_by_name']?.toString(),
    );
  }
}

class Report {
  final String id;
  final String description;
  final String? address;
  final double latitude;
  final double longitude;
  final ReportStatus status;
  final ReportCategory category;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int photosCount;
  final String? thumbnailUrl;
  final List<ReportPhoto> photos;
  final List<ReportPhoto> completionPhotos;
  final List<StatusHistoryEntry> statusHistory;
  final String? rejectionReason;
  final String? completionNote;
  final String? reporterName;
  final String? reporterPhone;
  final String? reporterEmail;

  const Report({
    required this.id,
    required this.description,
    required this.latitude,
    required this.longitude,
    required this.status,
    required this.category,
    required this.createdAt,
    required this.updatedAt,
    required this.photosCount,
    this.address,
    this.thumbnailUrl,
    this.photos = const [],
    this.completionPhotos = const [],
    this.statusHistory = const [],
    this.rejectionReason,
    this.completionNote,
    this.reporterName,
    this.reporterPhone,
    this.reporterEmail,
  });

  factory Report.fromJson(Map<String, dynamic> json) {
    final categoryJson = json['category'] is Map
        ? Map<String, dynamic>.from(json['category'] as Map)
        : <String, dynamic>{};
    final photosJson = json['photos'] is List
        ? json['photos'] as List
        : const [];
    final completionJson = json['completion_photos'] is List
        ? json['completion_photos'] as List
        : const [];
    final historyJson = json['status_history'] is List
        ? json['status_history'] as List
        : const [];
    final reporterJson = json['reporter'] is Map
        ? Map<String, dynamic>.from(json['reporter'] as Map)
        : const <String, dynamic>{};

    DateTime parseDate(dynamic value) {
      final parsed = DateTime.tryParse(value?.toString() ?? '');
      return (parsed ?? DateTime.fromMillisecondsSinceEpoch(0)).toLocal();
    }

    return Report(
      id: json['id']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      address: json['address']?.toString(),
      latitude: double.tryParse(json['latitude'].toString()) ?? 0,
      longitude: double.tryParse(json['longitude'].toString()) ?? 0,
      status: ReportStatus.fromApi(json['status']?.toString()),
      category: ReportCategory.fromJson(categoryJson),
      createdAt: parseDate(json['created_at']),
      updatedAt: parseDate(json['updated_at']),
      photosCount: int.tryParse(json['photos_count']?.toString() ?? '') ?? 0,
      thumbnailUrl: json['thumbnail_url']?.toString(),
      photos: photosJson
          .whereType<Map>()
          .map((item) => ReportPhoto.fromJson(Map<String, dynamic>.from(item)))
          .toList(),
      completionPhotos: completionJson
          .whereType<Map>()
          .map((item) => ReportPhoto.fromJson(Map<String, dynamic>.from(item)))
          .toList(),
      statusHistory: historyJson
          .whereType<Map>()
          .map(
            (item) =>
                StatusHistoryEntry.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList(),
      rejectionReason: json['rejection_reason']?.toString(),
      completionNote: json['completion_note']?.toString(),
      reporterName: reporterJson['full_name']?.toString(),
      reporterPhone: reporterJson['phone']?.toString(),
      reporterEmail: reporterJson['email']?.toString(),
    );
  }
}

class PagedReports {
  final List<Report> items;
  final int currentPage;
  final int lastPage;
  final int total;

  const PagedReports({
    required this.items,
    required this.currentPage,
    required this.lastPage,
    required this.total,
  });

  bool get hasMore => currentPage < lastPage;

  factory PagedReports.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is List ? json['data'] as List : const [];
    final meta = json['meta'] is Map
        ? Map<String, dynamic>.from(json['meta'] as Map)
        : <String, dynamic>{};
    return PagedReports(
      items: data
          .whereType<Map>()
          .map((item) => Report.fromJson(Map<String, dynamic>.from(item)))
          .toList(),
      currentPage: int.tryParse(meta['current_page']?.toString() ?? '') ?? 1,
      lastPage: int.tryParse(meta['last_page']?.toString() ?? '') ?? 1,
      total: int.tryParse(meta['total']?.toString() ?? '') ?? 0,
    );
  }
}
