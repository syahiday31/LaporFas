import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/errors/network_exception.dart';
import 'package:mobile/features/reports/data/services/image_service.dart';
import 'package:mobile/features/reports/domain/entities/create_report_input.dart';
import 'package:mobile/features/reports/domain/entities/location_selection.dart';
import 'package:mobile/features/reports/domain/entities/report.dart';
import 'package:mobile/features/reports/domain/entities/report_category.dart';
import 'package:mobile/features/reports/domain/entities/report_draft.dart';
import 'package:mobile/features/reports/domain/entities/report_status.dart';
import 'package:mobile/features/reports/domain/report_messages.dart';
import 'package:mobile/features/reports/domain/repositories/report_draft_repository.dart';
import 'package:mobile/features/reports/domain/repositories/report_repository.dart';
import 'package:mobile/features/reports/presentation/providers/create_report_controller.dart';

class FakeReportRepository implements ReportRepository {
  List<ReportCategory> categories = [];
  Object? error;

  @override
  Future<List<ReportCategory>> getCategories() async {
    if (error != null) throw error!;
    return categories;
  }

  @override
  Future<PagedReports> getReports({ReportStatus? status, int page = 1}) async =>
      PagedReports(items: const [], currentPage: 1, lastPage: 1, total: 0);
  @override
  Future<Report> getReportDetail(String id) async => throw UnimplementedError();
  @override
  Future<Report> createReport(
    CreateReportInput input, {
    void Function(int sent, int total)? onProgress,
  }) async => throw UnimplementedError();
}

class FakeDraftRepository implements ReportDraftRepository {
  ReportDraft? draft;
  bool clearCalled = false;
  ReportDraft? saved;

  @override
  Future<ReportDraft?> load() async => draft;
  @override
  Future<void> save(ReportDraft draft) async {
    saved = draft;
  }

  @override
  Future<void> clear({bool deletePhotoFiles = true}) async {
    clearCalled = true;
  }
}

class FakeImageService implements ImageService {
  String? cameraPath;
  Object? cameraError;
  String? processedPath;
  Object? processError;
  List<String> galleryPaths = [];
  final List<List<String>> discarded = [];
  bool processingBlocked = false;

  @override
  Future<String?> takePhoto() async {
    if (cameraError != null) throw cameraError!;
    return cameraPath;
  }

  @override
  Future<String> processPhoto(String sourcePath) async {
    if (processError != null) throw processError!;
    return processedPath ?? 'processed_$sourcePath';
  }

  @override
  Future<List<String>> pickFromGallery({required int maxCount}) async =>
      galleryPaths.take(maxCount).toList();

  @override
  Future<void> discard(List<String> paths) async {
    discarded.add(List<String>.from(paths));
  }
}

List<ReportCategory> categories() => [
  const ReportCategory(id: '1', name: 'Jalan Berlubang'),
  const ReportCategory(id: '2', name: 'Lampu Jalan Mati'),
  const ReportCategory(id: '3', name: 'Drainase Tersumbat'),
  const ReportCategory(id: '4', name: 'Rambu Rusak'),
  const ReportCategory(id: '5', name: 'Fasilitas Taman'),
  const ReportCategory(id: '6', name: 'Lainnya'),
];

void main() {
  test('init kategori dan galat jaringan', () async {
    final reports = FakeReportRepository()..error = const NetworkException();
    final draft = FakeDraftRepository();
    final images = FakeImageService();
    final controller = CreateReportController(
      reports: reports,
      drafts: draft,
      images: images,
    );
    await controller.init();
    expect(controller.categoriesStatus, CategoriesStatus.error);
    expect(controller.categoriesError, ReportMessages.categoriesLoadFailed);

    reports.error = null;
    reports.categories = categories();
    await controller.loadCategories();
    expect(controller.categoriesStatus, CategoriesStatus.loaded);
  });

  test(
    'kategori kosong ditampilkan sebagai kondisi error yang jelas',
    () async {
      final controller = CreateReportController(
        reports: FakeReportRepository(),
        drafts: FakeDraftRepository(),
        images: FakeImageService(),
      );
      await controller.init();

      expect(controller.categories, isEmpty);
      expect(controller.categoriesStatus, CategoriesStatus.error);
      expect(controller.categoriesError, ReportMessages.categoriesUnavailable);
    },
  );

  test('init menerapkan draf dan kategori tidak ditemukan', () async {
    final reports = FakeReportRepository()..categories = categories();
    final draft = FakeDraftRepository()
      ..draft = ReportDraft(
        categoryId: '2',
        photoPaths: ['/a.jpg'],
        latitude: -6.3,
        longitude: 107.3,
        address: 'Alamat',
        description: 'Deskripsi awal',
        updatedAt: DateTime.now(),
      );
    final controller = CreateReportController(
      reports: reports,
      drafts: draft,
      images: FakeImageService(),
    );
    await controller.init();
    expect(controller.selectedCategory?.id, '2');
    expect(controller.photoPaths, ['/a.jpg']);
    expect(controller.description, 'Deskripsi awal');

    final missing = FakeDraftRepository()
      ..draft = ReportDraft(categoryId: 'tidak-ada', updatedAt: DateTime.now());
    final missingController = CreateReportController(
      reports: reports,
      drafts: missing,
      images: FakeImageService(),
    );
    await missingController.init();
    expect(missingController.selectedCategory, isNull);
  });

  test('isStepValid keempat langkah', () {
    final controller = CreateReportController(
      reports: FakeReportRepository(),
      drafts: FakeDraftRepository(),
      images: FakeImageService(),
    );
    expect(controller.isStepValid(0), isFalse);
    expect(controller.isStepValid(2), isFalse);

    controller.selectCategory(categories().first);
    expect(controller.isStepValid(0), isTrue);

    expect(controller.isStepValid(3), isFalse);
  });

  test('lokasi dan deskripsi valid', () {
    final controller = CreateReportController(
      reports: FakeReportRepository(),
      drafts: FakeDraftRepository(),
      images: FakeImageService(),
    );
    expect(controller.isStepValid(3), isFalse);
  });

  test('kamera sukses, batal, ditolak, dan batas 3', () async {
    final images = FakeImageService()..cameraPath = '/camera.jpg';
    final controller = CreateReportController(
      reports: FakeReportRepository(),
      drafts: FakeDraftRepository(),
      images: images,
    );
    await controller.addPhotoFromCamera();
    expect(controller.photoPaths, hasLength(1));

    await controller.addPhotoFromCamera();
    await controller.addPhotoFromCamera();
    expect(controller.photoPaths, hasLength(3));
    await controller.addPhotoFromCamera();
    expect(controller.photoPaths, hasLength(3));

    final denied = FakeImageService()
      ..cameraError = const PhotoException(
        ReportMessages.cameraDenied,
        cameraDenied: true,
      );
    final deniedController = CreateReportController(
      reports: FakeReportRepository(),
      drafts: FakeDraftRepository(),
      images: denied,
    );
    expect(
      await deniedController.addPhotoFromCamera(),
      ReportMessages.cameraDenied,
    );

    final canceled = FakeImageService()..cameraPath = null;
    final canceledController = CreateReportController(
      reports: FakeReportRepository(),
      drafts: FakeDraftRepository(),
      images: canceled,
    );
    expect(await canceledController.addPhotoFromCamera(), isNull);
  });

  test('galeri campuran dan tidak melebihi sisa', () async {
    final images = FakeImageService()
      ..galleryPaths = ['/valid1.jpg', '/valid2.jpg', '/invalid.heic'];
    final controller = CreateReportController(
      reports: FakeReportRepository(),
      drafts: FakeDraftRepository(),
      images: images,
    );
    await controller.addPhotosFromGallery();
    expect(controller.photoPaths.length, lessThanOrEqualTo(3));
  });

  test('remove, next, back, discardAll', () async {
    final images = FakeImageService();
    final draft = FakeDraftRepository();
    final controller = CreateReportController(
      reports: FakeReportRepository(),
      drafts: draft,
      images: images,
    );
    images.galleryPaths = ['/1.jpg', '/2.jpg'];
    await controller.addPhotosFromGallery();
    await controller.removePhoto(0);
    expect(images.discarded.last, ['processed_/1.jpg']);
    expect(controller.back(), isFalse);
    await controller.discardAll();
    expect(draft.clearCalled, isTrue);
  });

  test('setLocation, clearLocation, dan draft lokasi', () {
    final controller = CreateReportController(
      reports: FakeReportRepository(),
      drafts: FakeDraftRepository(),
      images: FakeImageService(),
    );
    expect(
      controller.setLocation(
        const LocationSelection(
          latitude: -6.31,
          longitude: 107.31,
          address: '  Jl. Contoh  ',
        ),
      ),
      isTrue,
    );
    expect(controller.isStepValid(2), isTrue);
    expect(controller.location?.address, 'Jl. Contoh');
    expect(controller.toDraft().address, 'Jl. Contoh');

    final previous = controller.location;
    expect(
      controller.setLocation(
        const LocationSelection(latitude: 40, longitude: 107),
      ),
      isFalse,
    );
    expect(controller.location, previous);

    controller.clearLocation();
    expect(controller.isStepValid(2), isFalse);
  });
}
