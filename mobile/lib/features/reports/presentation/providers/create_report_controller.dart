import 'package:flutter/foundation.dart';

import '../../../../core/errors/api_exception.dart';
import '../../../../core/errors/network_exception.dart';
import '../../data/services/image_service.dart';
import '../../domain/entities/report_category.dart';
import '../../domain/entities/location_selection.dart';
import '../../domain/entities/create_report_input.dart';
import '../../domain/entities/report.dart';
import '../../domain/entities/submit_result.dart';
import '../../domain/entities/report_draft.dart';
import '../../domain/report_messages.dart';
import '../../domain/report_rules.dart';
import '../../domain/repositories/report_draft_repository.dart';
import '../../domain/repositories/report_repository.dart';

enum CategoriesStatus { loading, loaded, error }

class CreateReportController extends ChangeNotifier {
  CreateReportController({
    required this.reports,
    required this.drafts,
    required this.images,
  });

  final ReportRepository reports;
  final ReportDraftRepository drafts;
  final ImageService images;

  static const int stepCount = 4;
  static const int summaryStep = 4;

  int _currentStep = 0;
  List<ReportCategory> _categories = [];
  CategoriesStatus _categoriesStatus = CategoriesStatus.loading;
  String? _categoriesError;
  ReportCategory? _selectedCategory;
  List<String> _photoPaths = [];
  bool _isProcessingPhoto = false;
  double? _latitude;
  double? _longitude;
  String? _address;
  String _description = '';
  int _requestId = 0;
  bool _disposed = false;
  bool _returnToSummary = false;
  bool _isSubmitting = false;
  double _uploadProgress = 0;
  int _uploadingPhotoIndex = 0;
  Report? _createdReport;

  int get currentStep => _currentStep;
  List<ReportCategory> get categories => List.unmodifiable(_categories);
  CategoriesStatus get categoriesStatus => _categoriesStatus;
  String? get categoriesError => _categoriesError;
  ReportCategory? get selectedCategory => _selectedCategory;
  List<String> get photoPaths => List.unmodifiable(_photoPaths);
  bool get isProcessingPhoto => _isProcessingPhoto;
  double? get latitude => _latitude;
  double? get longitude => _longitude;
  String? get address => _address;
  String get description => _description;
  bool get canAddPhoto =>
      _photoPaths.length < ReportRules.maxPhotos && !_isProcessingPhoto;
  bool get hasInput =>
      _selectedCategory != null ||
      _photoPaths.isNotEmpty ||
      _latitude != null ||
      _description.trim().isNotEmpty;
  bool get isCurrentStepValid => isStepValid(_currentStep);
  bool get isSubmitting => _isSubmitting;
  double get uploadProgress => _uploadProgress;
  int get uploadingPhotoIndex => _uploadingPhotoIndex;
  Report? get createdReport => _createdReport;
  String? get descriptionError => _description.trim().isEmpty
      ? null
      : ReportRules.validateDescription(_description);
  int get descriptionLength => _description.length;
  LocationSelection? get location => _latitude == null || _longitude == null
      ? null
      : LocationSelection(
          latitude: _latitude!,
          longitude: _longitude!,
          address: _address,
        );
  ReportDraft? _draftToApply;

  bool isStepValid(int step) {
    switch (step) {
      case 0:
        return _selectedCategory != null;
      case 1:
        return _photoPaths.length >= ReportRules.minPhotos &&
            _photoPaths.length <= ReportRules.maxPhotos;
      case 2:
        return _latitude != null &&
            _longitude != null &&
            ReportRules.isInIndonesia(_latitude!, _longitude!);
      case 3:
        return ReportRules.validateDescription(_description) == null;
      case summaryStep:
        return !hasSummaryIssues;
      default:
        return false;
    }
  }

  String? issueFor(ReportSection section) {
    switch (section) {
      case ReportSection.category:
        return _selectedCategory == null
            ? ReportMessages.issueNoCategory
            : null;
      case ReportSection.photos:
        return _photoPaths.length < ReportRules.minPhotos
            ? ReportMessages.issueNoPhoto
            : null;
      case ReportSection.location:
        if (_latitude == null || _longitude == null) {
          return ReportMessages.issueNoLocation;
        }
        return ReportRules.isInIndonesia(_latitude!, _longitude!)
            ? null
            : ReportMessages.outsideIndonesia;
      case ReportSection.description:
        return ReportRules.validateDescription(_description);
    }
  }

  bool get hasSummaryIssues =>
      ReportSection.values.any((section) => issueFor(section) != null);

  Future<void> init() async {
    await Future.wait([loadCategories(), _restoreDraft()]);
    if (_disposed) return;
    if (_draftToApply != null) {
      _applyDraft(_draftToApply!);
      _draftToApply = null;
    }

    _currentStep = 0;
    for (var step = 0; step < stepCount; step++) {
      if (!isStepValid(step)) {
        _currentStep = step;
        break;
      }
    }
    if (isStepValid(0) && isStepValid(1) && isStepValid(2) && isStepValid(3)) {
      _currentStep = 3;
    }
    _notify();
  }

  Future<void> _restoreDraft() async {
    try {
      final draft = await drafts.load();
      if (_disposed || draft == null) return;
      _draftToApply = draft;
    } catch (_) {}
  }

  void _applyDraft(ReportDraft draft) {
    ReportCategory? category;
    if (draft.categoryId != null) {
      for (final item in _categories) {
        if (item.id == draft.categoryId) {
          category = item;
          break;
        }
      }
    }
    _selectedCategory = category;
    _photoPaths = List<String>.from(draft.photoPaths);
    _latitude = draft.latitude;
    _longitude = draft.longitude;
    _address = draft.address;
    _description = draft.description;
  }

  Future<void> loadCategories() async {
    final requestId = ++_requestId;
    _categoriesStatus = CategoriesStatus.loading;
    _categoriesError = null;
    _notify();
    try {
      final result = await reports.getCategories();
      if (_disposed || requestId != _requestId) return;
      _categories = List.unmodifiable(result);
      _categoriesStatus = result.isEmpty
          ? CategoriesStatus.error
          : CategoriesStatus.loaded;
      if (result.isEmpty) {
        _categoriesError = ReportMessages.categoriesUnavailable;
      }
      _notify();
      if (_selectedCategory != null) {
        _selectedCategory = _categories.cast<ReportCategory?>().firstWhere(
          (item) => item?.id == _selectedCategory?.id,
          orElse: () => null,
        );
        _notify();
      }
    } catch (error) {
      if (_disposed || requestId != _requestId) return;
      _categoriesStatus = CategoriesStatus.error;
      _categoriesError = _messageFor(error);
      _notify();
    }
  }

  void selectCategory(ReportCategory category) {
    if (_isSubmitting) return;
    _selectedCategory = category;
    _notify();
  }

  Future<String?> addPhotoFromCamera() async {
    if (_isSubmitting) return null;
    if (!canAddPhoto) return null;
    _isProcessingPhoto = true;
    _notify();
    try {
      final source = await images.takePhoto();
      if (source == null) return null;
      final processed = await images.processPhoto(source);
      if (_disposed) return null;
      _photoPaths = [..._photoPaths, processed];
      return null;
    } on PhotoException catch (error) {
      return error.message;
    } catch (_) {
      return ReportMessages.photoProcessFailed;
    } finally {
      _isProcessingPhoto = false;
      _notify();
    }
  }

  Future<String?> addPhotosFromGallery() async {
    if (_isSubmitting) return null;
    if (!canAddPhoto) return null;
    _isProcessingPhoto = true;
    _notify();
    String? firstError;
    try {
      final remaining = ReportRules.maxPhotos - _photoPaths.length;
      final sources = await images.pickFromGallery(maxCount: remaining);
      for (final source in sources.take(remaining)) {
        try {
          final processed = await images.processPhoto(source);
          if (_disposed) return firstError;
          _photoPaths = [..._photoPaths, processed];
        } on PhotoException catch (error) {
          firstError ??= error.message;
        } catch (_) {
          firstError ??= ReportMessages.invalidPhoto;
        }
        if (_photoPaths.length >= ReportRules.maxPhotos) break;
      }
      return firstError;
    } finally {
      _isProcessingPhoto = false;
      _notify();
    }
  }

  Future<void> removePhoto(int index) async {
    if (_isSubmitting) return;
    if (index < 0 || index >= _photoPaths.length) return;
    final path = _photoPaths[index];
    _photoPaths = List<String>.from(_photoPaths)..removeAt(index);
    _notify();
    await images.discard([path]);
  }

  bool next() {
    if (_isSubmitting) return false;
    if (isCurrentStepValid) {
      if (_currentStep == 3) {
        _currentStep = summaryStep;
        _returnToSummary = false;
        _notify();
        return true;
      }
      if (_returnToSummary) {
        if (isCurrentStepValid) {
          _currentStep = summaryStep;
          _returnToSummary = false;
          _notify();
          return true;
        }
        return false;
      }
      if (_currentStep < stepCount - 1) {
        _currentStep++;
      }
      _notify();
      return true;
    }
    return false;
  }

  bool back() {
    if (_isSubmitting) return false;
    if (_currentStep == summaryStep) {
      _currentStep = 3;
      _returnToSummary = false;
      _notify();
      return true;
    }
    if (_returnToSummary) {
      _currentStep = summaryStep;
      _returnToSummary = false;
      _notify();
      return true;
    }
    if (_currentStep > 0) {
      _currentStep--;
      _notify();
      return true;
    }
    return false;
  }

  bool setLocation(LocationSelection selection) {
    if (_isSubmitting) return false;
    if (!ReportRules.isInIndonesia(selection.latitude, selection.longitude)) {
      return false;
    }
    _latitude = selection.latitude;
    _longitude = selection.longitude;
    final trimmedAddress = selection.address?.trim();
    _address = trimmedAddress == null || trimmedAddress.isEmpty
        ? null
        : trimmedAddress;
    _notify();
    return true;
  }

  void clearLocation() {
    if (_isSubmitting) return;
    _latitude = null;
    _longitude = null;
    _address = null;
    _notify();
  }

  Future<void> discardAll() async {
    _returnToSummary = false;
    _createdReport = null;
    _uploadProgress = 0;
    await images.discard(List<String>.from(_photoPaths));
    await drafts.clear();
    _selectedCategory = null;
    _photoPaths = [];
    _latitude = null;
    _longitude = null;
    _address = null;
    _description = '';
    _currentStep = 0;
    _notify();
  }

  ReportDraft toDraft() {
    return ReportDraft(
      categoryId: _selectedCategory?.id,
      categoryName: _selectedCategory?.name,
      photoPaths: List<String>.from(_photoPaths),
      latitude: _latitude,
      longitude: _longitude,
      address: _address,
      description: _description,
      updatedAt: DateTime.now(),
    );
  }

  void setDescription(String value) {
    if (_isSubmitting) return;
    _description = value;
    _notify();
  }

  void editSection(ReportSection section) {
    if (_isSubmitting) return;
    _returnToSummary = true;
    _currentStep = section.index;
    _notify();
  }

  Future<SubmitResult> submit() async {
    if (_isSubmitting) {
      return const SubmitResult.failed(null);
    }
    for (final section in ReportSection.values) {
      final issue = issueFor(section);
      if (issue != null) {
        return SubmitResult.invalid(issue);
      }
    }

    final inputAddress = _address?.trim();
    final input = CreateReportInput(
      categoryId: _selectedCategory!.id,
      description: _description.trim(),
      latitude: _latitude!,
      longitude: _longitude!,
      address: inputAddress == null || inputAddress.isEmpty
          ? null
          : inputAddress,
      photoPaths: List<String>.from(_photoPaths),
    );
    final photoCount = input.photoPaths.length;

    _isSubmitting = true;
    _uploadProgress = 0;
    _uploadingPhotoIndex = 0;
    _notify();

    try {
      final report = await reports.createReport(
        input,
        onProgress: (sent, total) {
          if (_disposed) return;
          _uploadProgress = total == 0
              ? 0
              : (sent / total).clamp(0.0, 1.0).toDouble();
          if (photoCount > 0) {
            _uploadingPhotoIndex = (_uploadProgress * photoCount).floor() + 1;
            if (_uploadingPhotoIndex > photoCount) {
              _uploadingPhotoIndex = photoCount;
            }
          }
          _notify();
        },
      );
      _createdReport = report;
      try {
        await drafts.clear(deletePhotoFiles: true);
      } catch (_) {}
      _selectedCategory = null;
      _photoPaths = [];
      _latitude = null;
      _longitude = null;
      _address = null;
      _description = '';
      _returnToSummary = false;
      _uploadProgress = 1;
      _notify();
      return SubmitResult.success(report);
    } on NetworkException {
      try {
        await drafts.save(toDraft());
      } catch (_) {}
      return const SubmitResult.noInternet(
        ReportMessages.noInternetSavedDialog,
      );
    } on ApiException catch (error) {
      return SubmitResult.failed(error.message);
    } catch (_) {
      return const SubmitResult.failed('Terjadi kesalahan pada server.');
    } finally {
      _isSubmitting = false;
      _uploadingPhotoIndex = 0;
      _notify();
    }
  }

  String _messageFor(Object error) {
    if (error is NetworkException) return ReportMessages.categoriesLoadFailed;
    if (error is ApiException) return error.message;
    if (error is FormatException) {
      return ReportMessages.categoriesResponseInvalid;
    }
    return ReportMessages.categoriesLoadFailed;
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
