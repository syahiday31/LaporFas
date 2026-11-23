class ReportCategory {
  final String id;
  final String name;
  final String? description;

  const ReportCategory({
    required this.id,
    required this.name,
    this.description,
  });

  factory ReportCategory.fromJson(Map<String, dynamic> json) {
    return ReportCategory(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString(),
    );
  }
}
