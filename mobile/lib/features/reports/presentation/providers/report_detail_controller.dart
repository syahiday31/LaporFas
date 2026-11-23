import 'package:flutter/foundation.dart';

import '../../../../core/errors/api_exception.dart';
import '../../../../core/errors/network_exception.dart';
import '../../domain/entities/report.dart';
import '../../domain/report_messages.dart';
import '../../domain/report_timeline.dart';
import '../../domain/repositories/report_repository.dart';

enum ReportDetailStatus { loading, loaded, error }

class ReportDetailController extends ChangeNotifier {
  ReportDetailController({
    required this.repository,
    required this.reportId,
    this.initial,
  }) {
    if (initial != null && initial!.statusHistory.isNotEmpty) {
      _status = ReportDetailStatus.loaded;
      _report = initial;
    } else if (initial != null) {
      _status = ReportDetailStatus.loading;
      _report = initial;
    } else {
      _status = ReportDetailStatus.loading;
    }
  }

  final ReportRepository repository;
  final String reportId;
  final Report? initial;

  ReportDetailStatus _status = ReportDetailStatus.loading;
  Report? _report;
  String _errorMessage = '';
  bool _isRefreshing = false;
  int _requestId = 0;
  bool _disposed = false;

  ReportDetailStatus get status => _status;
  Report? get report => _report;
  String get errorMessage => _errorMessage;
  bool get isRefreshing => _isRefreshing;
  List<TimelineStep> get timeline =>
      _report == null ? const [] : buildTimeline(_report!);
  String? get rejectionReason => _report?.rejectionReason;
  String? get completionNote => _report?.completionNote;
  List<ReportPhoto> get photos => _report?.photos ?? const [];
  List<ReportPhoto> get completionPhotos =>
      _report?.completionPhotos ?? const [];

  Future<void> load() async {
    if (_status == ReportDetailStatus.loaded) {
      await refresh();
      return;
    }
    final requestId = ++_requestId;
    _status = ReportDetailStatus.loading;
    _errorMessage = '';
    _notify();
    await _fetch(requestId, asLoad: true);
  }

  Future<String?> refresh() async {
    if (_disposed) return null;
    final requestId = ++_requestId;
    _isRefreshing = true;
    _notify();

    try {
      final result = await repository.getReportDetail(reportId);
      if (_disposed || requestId != _requestId) return null;
      _report = result;
      _status = ReportDetailStatus.loaded;
      _errorMessage = '';
      _isRefreshing = false;
      _notify();
      return null;
    } catch (error) {
      if (_disposed || requestId != _requestId) return null;
      final message = _messageFor(error);
      _isRefreshing = false;
      if (_report != null) {
        _notify();
        return message;
      }
      _errorMessage = message;
      _status = ReportDetailStatus.error;
      _notify();
      return null;
    }
  }

  Future<void> _fetch(int requestId, {required bool asLoad}) async {
    try {
      final result = await repository.getReportDetail(reportId);
      if (_disposed || requestId != _requestId) return;
      _report = result;
      _status = ReportDetailStatus.loaded;
      _errorMessage = '';
      _notify();
    } catch (error) {
      if (_disposed || requestId != _requestId) return;
      _errorMessage = _messageFor(error);
      _status = ReportDetailStatus.error;
      _notify();
    }
  }

  String _messageFor(Object error) {
    if (error is NetworkException) {
      return ReportMessages.loadFailed;
    }
    if (error is ApiException) {
      return error.message;
    }
    return ReportMessages.loadFailed;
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
