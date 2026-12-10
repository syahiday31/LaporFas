import 'package:flutter/foundation.dart';

import '../../../../core/errors/api_exception.dart';
import '../../../../core/errors/network_exception.dart';
import '../../domain/entities/report.dart';
import '../../domain/entities/report_status.dart';
import '../../domain/report_messages.dart';
import '../../domain/repositories/report_repository.dart';

enum MyReportsStatus { loading, loaded, error }

class MyReportsController extends ChangeNotifier {
  MyReportsController(this.repository);

  final ReportRepository repository;

  MyReportsStatus _status = MyReportsStatus.loading;
  List<Report> _items = [];
  ReportStatus? _filter;
  String _errorMessage = '';
  bool _hasMore = false;
  bool _isLoadingMore = false;
  int _currentPage = 1;
  int _requestId = 0;
  bool _disposed = false;

  MyReportsStatus get status => _status;
  List<Report> get items => List.unmodifiable(_items);
  ReportStatus? get filter => _filter;
  String get errorMessage => _errorMessage;
  bool get hasMore => _hasMore;
  bool get isLoadingMore => _isLoadingMore;
  bool get isEmpty => _status == MyReportsStatus.loaded && _items.isEmpty;

  Future<void> load() async {
    final requestId = ++_requestId;
    _currentPage = 1;
    _isLoadingMore = false;
    _status = MyReportsStatus.loading;
    _errorMessage = '';
    _notify();

    try {
      final result = await repository.getReports(status: _filter, page: 1);
      if (_disposed || requestId != _requestId) return;
      _items = List.unmodifiable(result.items);
      _currentPage = result.currentPage;
      _hasMore = result.hasMore;
      _status = MyReportsStatus.loaded;
      _notify();
    } catch (error) {
      if (_disposed || requestId != _requestId) return;
      _errorMessage = _messageFor(error);
      _status = MyReportsStatus.error;
      _notify();
    }
  }

  void selectFilter(ReportStatus? status) {
    if (status == _filter) return;
    _filter = status;
    load();
  }

  Future<String?> refresh() async {
    final requestId = ++_requestId;
    final hadData = _items.isNotEmpty;
    _isLoadingMore = false;

    try {
      final result = await repository.getReports(status: _filter, page: 1);
      if (_disposed || requestId != _requestId) return null;
      _items = List.unmodifiable(result.items);
      _currentPage = result.currentPage;
      _hasMore = result.hasMore;
      _status = MyReportsStatus.loaded;
      _errorMessage = '';
      _notify();
      return null;
    } catch (error) {
      if (_disposed || requestId != _requestId) return null;
      final message = _messageFor(error);
      if (hadData) {
        _notify();
        return message;
      }
      _errorMessage = message;
      _status = MyReportsStatus.error;
      _notify();
      return null;
    }
  }

  Future<String?> loadMore() async {
    if (_status != MyReportsStatus.loaded || !_hasMore || _isLoadingMore) {
      return null;
    }

    final requestId = _requestId;
    final nextPage = _currentPage + 1;
    _isLoadingMore = true;
    _notify();

    try {
      final result = await repository.getReports(
        status: _filter,
        page: nextPage,
      );
      if (_disposed || requestId != _requestId) return null;
      _items = List.unmodifiable([..._items, ...result.items]);
      _currentPage = result.currentPage;
      _hasMore = result.hasMore;
      _isLoadingMore = false;
      _notify();
      return null;
    } catch (error) {
      if (_disposed || requestId != _requestId) return null;
      _isLoadingMore = false;
      _notify();
      return _messageFor(error);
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
