class ReportDraft {
  static const Object _unset = Object();

  final String? categoryId;
  final String? categoryName;
  final List<String> photoPaths;
  final double? latitude;
  final double? longitude;
  final String? address;
  final String description;
  final DateTime updatedAt;

  const ReportDraft({
    this.categoryId,
    this.categoryName,
    this.photoPaths = const [],
    this.latitude,
    this.longitude,
    this.address,
    this.description = '',
    required this.updatedAt,
  });

  bool get isEmpty =>
      categoryId == null &&
      photoPaths.isEmpty &&
      latitude == null &&
      longitude == null &&
      description.trim().isEmpty;

  Map<String, dynamic> toJson() => {
    'category_id': categoryId,
    'category_name': categoryName,
    'photo_paths': photoPaths,
    'latitude': latitude,
    'longitude': longitude,
    'address': address,
    'description': description,
    'updated_at': updatedAt.toIso8601String(),
  };

  factory ReportDraft.fromJson(Map<String, dynamic> json) {
    final photos = json['photo_paths'] is List
        ? json['photo_paths'] as List
        : const [];
    return ReportDraft(
      categoryId: json['category_id']?.toString(),
      categoryName: json['category_name']?.toString(),
      photoPaths: photos.map((item) => item.toString()).toList(),
      latitude: double.tryParse(json['latitude']?.toString() ?? ''),
      longitude: double.tryParse(json['longitude']?.toString() ?? ''),
      address: json['address']?.toString(),
      description: json['description']?.toString() ?? '',
      updatedAt:
          DateTime.tryParse(json['updated_at']?.toString() ?? '')?.toLocal() ??
          DateTime.fromMillisecondsSinceEpoch(0).toLocal(),
    );
  }

  ReportDraft copyWith({
    Object? categoryId = _unset,
    Object? categoryName = _unset,
    Object? photoPaths = _unset,
    Object? latitude = _unset,
    Object? longitude = _unset,
    Object? address = _unset,
    Object? description = _unset,
    Object? updatedAt = _unset,
  }) {
    return ReportDraft(
      categoryId: identical(categoryId, _unset)
          ? this.categoryId
          : categoryId as String?,
      categoryName: identical(categoryName, _unset)
          ? this.categoryName
          : categoryName as String?,
      photoPaths: identical(photoPaths, _unset)
          ? this.photoPaths
          : photoPaths as List<String>,
      latitude: identical(latitude, _unset)
          ? this.latitude
          : latitude as double?,
      longitude: identical(longitude, _unset)
          ? this.longitude
          : longitude as double?,
      address: identical(address, _unset) ? this.address : address as String?,
      description: identical(description, _unset)
          ? this.description
          : (description as String?) ?? '',
      updatedAt: identical(updatedAt, _unset)
          ? this.updatedAt
          : (updatedAt as DateTime?) ?? this.updatedAt,
    );
  }
}
