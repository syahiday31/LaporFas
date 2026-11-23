import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/errors/api_exception.dart';
import 'package:mobile/core/errors/network_exception.dart';
import 'package:mobile/features/reports/data/services/image_service.dart';
import 'package:mobile/features/reports/domain/entities/create_report_input.dart';
import 'package:mobile/features/reports/domain/entities/location_selection.dart';
import 'package:mobile/features/reports/domain/entities/report.dart';
import 'package:mobile/features/reports/domain/entities/report_category.dart';
import 'package:mobile/features/reports/domain/entities/report_draft.dart';
import 'package:mobile/features/reports/domain/entities/report_status.dart';
import 'package:mobile/features/reports/domain/entities/submit_result.dart';
import 'package:mobile/features/reports/domain/report_messages.dart';
import 'package:mobile/features/reports/domain/repositories/report_draft_repository.dart';
import 'package:mobile/features/reports/domain/repositories/report_repository.dart';
import 'package:mobile/features/reports/presentation/providers/create_report_controller.dart';

class FakeSubmitRepository implements ReportRepository {
  Object? error;
  CreateReportInput? input;
  void Function(int sent, int total)? progress;
  int calls = 0;
  Report report = Report(
    id: 'created',
    description: 'Deskripsi',
    latitude: -6.31,
    longitude: 107.31,
    status: ReportStatus.menungguVerifikasi,
    category: const ReportCategory(id: '1', name: 'Jalan Berlubang'),
    createdAt: DateTime(2026),
    updatedAt: DateTime(2026),
    photosCount: 1,
  );

  @override
  Future<Report> createReport(
    CreateReportInput input, {
    void Function(int sent, int total)? onProgress,
  }) async {
    calls++;
    this.input = input;
    progress = onProgress;
    if (error != null) throw error!;
    progress?.call(50, 100);
    return report;
  }

  @override
  Future<List<ReportCategory>> getCategories() async => const [
    ReportCategory(id: '1', name: 'Jalan Berlubang'),
  ];
  @override
  Future<PagedReports> getReports({ReportStatus? status, int page = 1}) async =>
      PagedReports(items: const [], currentPage: 1, lastPage: 1, total: 0);
  @override
  Future<Report> getReportDetail(String id) async => report;
}

class FakeSubmitDraft implements ReportDraftRepository {
  bool clearCalled = false;
  bool deletePhotoFiles = true;
  ReportDraft? saved;

  @override
  Future<void> clear({bool deletePhotoFiles = true}) async {
    clearCalled = true;
    this.deletePhotoFiles = deletePhotoFiles;
  }

  @override
  Future<ReportDraft?> load() async => null;
  @override
  Future<void> save(ReportDraft draft) async {
    saved = draft;
  }
}

class FakeSubmitImages extends ImageService {
  final discarded = <List<String>>[];
  String? cameraPath;
  List<String> galleryPaths = [];
  @override
  Future<void> discard(List<String> paths) async {
    discarded.add(List<String>.from(paths));
  }

  @override
  Future<String?> takePhoto() async => cameraPath;
  @override
  Future<List<String>> pickFromGallery({required int maxCount}) async =>
      galleryPaths.take(maxCount).toList();
  @override
  Future<String> processPhoto(String sourcePath) async => sourcePath;
}

CreateReportController validController({
  required FakeSubmitRepository repository,
  required FakeSubmitDraft draft,
  FakeSubmitImages? images,
}) {
  final controller = CreateReportController(
    reports: repository,
    drafts: draft,
    images: images ?? FakeSubmitImages(),
  );
  controller.selectCategory(
    const ReportCategory(id: '1', name: 'Jalan Berlubang'),
  );
  controller.photoPaths;
  return controller;
}

void prepareValid(CreateReportController controller) {
  controller.selectCategory(
    const ReportCategory(id: '1', name: 'Jalan Berlubang'),
  );
  controller.photoPaths;
  controller.setLocation(
    const LocationSelection(
      latitude: -6.31,
      longitude: 107.31,
      address: '  Jl. Contoh  ',
    ),
  );
  controller.setDescription('Deskripsi lengkap');
}

void main() {
  test('ringkasan, issue, next/back, dan editSection', () {
    final repository = FakeSubmitRepository();
    final draft = FakeSubmitDraft();
    final controller = validController(repository: repository, draft: draft);
    expect(controller.hasSummaryIssues, isTrue);
    expect(controller.issueFor(ReportSection.category), isNull);
    expect(
      controller.issueFor(ReportSection.photos),
      ReportMessages.issueNoPhoto,
    );

    controller.setLocation(
      const LocationSelection(latitude: -6.31, longitude: 107.31),
    );
    controller.setDescription('Deskripsi lengkap');
    final photos = controller.photoPaths;
    expect(photos, isEmpty);

    controller.editSection(ReportSection.photos);
    expect(controller.currentStep, 1);
    expect(controller.back(), isTrue);
    expect(controller.currentStep, 4);

    controller.setDescription('');
    expect(controller.descriptionError, isNull);
    controller.setDescription('abc');
    expect(controller.descriptionError, ReportMessages.descriptionMin);
    controller.setDescription('abcdefghij');
    expect(controller.descriptionError, isNull);
  });

  test(
    'submit sukses mengirim input, clear draft, dan mengosongkan state',
    () async {
      final repository = FakeSubmitRepository();
      final draft = FakeSubmitDraft();
      final images = FakeSubmitImages();
      final controller = CreateReportController(
        reports: repository,
        drafts: draft,
        images: images,
      );
      prepareValid(controller);
      images.galleryPaths = ['/a.jpg'];
      await controller.addPhotosFromGallery();
      final result = await controller.submit();
      expect(result.outcome, SubmitOutcome.success);
      expect(repository.input?.description, 'Deskripsi lengkap');
      expect(repository.input?.address, 'Jl. Contoh');
      expect(draft.clearCalled, isTrue);
      expect(draft.deletePhotoFiles, isTrue);
      expect(controller.createdReport, isNotNull);
      expect(controller.photoPaths, isEmpty);
    },
  );

  test('NetworkException menyimpan draf', () async {
    final repository = FakeSubmitRepository()..error = const NetworkException();
    final draft = FakeSubmitDraft();
    final images = FakeSubmitImages();
    final controller = CreateReportController(
      reports: repository,
      drafts: draft,
      images: images,
    );
    prepareValid(controller);
    images.galleryPaths = ['/a.jpg'];
    await controller.addPhotosFromGallery();
    final result = await controller.submit();
    expect(result.outcome, SubmitOutcome.noInternet);
    expect(draft.saved, isNotNull);
  });

  test('ApiException tidak menyimpan draf', () async {
    final repository = FakeSubmitRepository()
      ..error = const ApiException(
        message: 'Lokasi harus berada di wilayah Indonesia.',
        statusCode: 422,
      );
    final draft = FakeSubmitDraft();
    final images = FakeSubmitImages();
    final controller = CreateReportController(
      reports: repository,
      drafts: draft,
      images: images,
    );
    prepareValid(controller);
    images.galleryPaths = ['/a.jpg'];
    await controller.addPhotosFromGallery();
    final result = await controller.submit();
    expect(result.outcome, SubmitOutcome.failed);
    expect(draft.saved, isNull);
  });
}
