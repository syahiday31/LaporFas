class CreateReportInput {
  final String categoryId;
  final String description;
  final double latitude;
  final double longitude;
  final String? address;
  final List<String> photoPaths;

  const CreateReportInput({
    required this.categoryId,
    required this.description,
    required this.latitude,
    required this.longitude,
    required this.photoPaths,
    this.address,
  });
}
