import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/errors/api_exception.dart';
import 'package:mobile/core/errors/network_exception.dart';
import 'package:mobile/features/reports/domain/entities/create_report_input.dart';
import 'package:mobile/features/reports/domain/entities/report.dart';
import 'package:mobile/features/reports/domain/entities/report_category.dart';
import 'package:mobile/features/reports/domain/entities/report_status.dart';
import 'package:mobile/features/reports/domain/report_messages.dart';
import 'package:mobile/features/reports/domain/repositories/report_repository.dart';
import 'package:mobile/features/reports/presentation/providers/report_detail_controller.dart';

class FakeDetailRepository implements ReportRepository {
  Report? detail;
  Object? error;
  int detailCalls = 0;
  Completer<Report>? completer;

  @override
  Future<Report> getReportDetail(String id) async {
    detailCalls++;
    if (completer != null) return completer!.future;
    if (error != null) throw error!;
    return detail!;
  }

  @override
  Future<List<ReportCategory>> getCategories() async => [];
  @override
  Future<PagedReports> getReports({ReportStatus? status, int page = 1}) async =>
      PagedReports(items: const [], currentPage: 1, lastPage: 1, total: 0);
  @override
  Future<Report> createReport(
    CreateReportInput input, {
    void Function(int sent, int total)? onProgress,
  }) async => throw UnimplementedError();
}

Report detailReport({
  ReportStatus status = ReportStatus.menungguVerifikasi,
  List<StatusHistoryEntry> history = const [],
  String? description,
}) {
  return Report(
    id: '1',
    description: description ?? 'Deskripsi',
    latitude: -6.31,
    longitude: 107.31,
    status: status,
    category: const ReportCategory(id: 'cat', name: 'Jalan Berlubang'),
    createdAt: DateTime(2026, 11, 20),
    updatedAt: DateTime(2026, 11, 20),
    photosCount: 0,
    statusHistory: history,
  );
}

void main() {
  test('tanpa initial load sukses dan galat', () async {
    final repository = FakeDetailRepository()
      ..detail = detailReport(
        history: [
          StatusHistoryEntry(
            id: 'h',
            oldStatus: null,
            newStatus: ReportStatus.menungguVerifikasi,
            createdAt: DateTime(2026, 11, 20),
          ),
        ],
      );
    final controller = ReportDetailController(
      repository: repository,
      reportId: '1',
    );
    await controller.load();
    expect(controller.status, ReportDetailStatus.loaded);
    expect(controller.timeline, isNotEmpty);

    final network = FakeDetailRepository()..error = const NetworkException();
    final networkController = ReportDetailController(
      repository: network,
      reportId: '1',
    );
    await networkController.load();
    expect(networkController.status, ReportDetailStatus.error);
    expect(networkController.errorMessage, ReportMessages.loadFailed);

    final api = FakeDetailRepository()
      ..error = const ApiException(
        message: 'Laporan tidak ditemukan.',
        statusCode: 404,
      );
    final apiController = ReportDetailController(
      repository: api,
      reportId: '404',
    );
    await apiController.load();
    expect(apiController.errorMessage, 'Laporan tidak ditemukan.');
  });

  test('initial detail langsung loaded dan refresh', () async {
    final initial = detailReport(
      history: [
        StatusHistoryEntry(
          id: 'h',
          oldStatus: null,
          newStatus: ReportStatus.menungguVerifikasi,
          createdAt: DateTime(2026, 11, 20),
        ),
      ],
      description: 'lama',
    );
    final repository = FakeDetailRepository()
      ..detail = detailReport(description: 'baru');
    final controller = ReportDetailController(
      repository: repository,
      reportId: '1',
      initial: initial,
    );
    expect(controller.status, ReportDetailStatus.loaded);
    expect(repository.detailCalls, 0);
    expect(await controller.refresh(), isNull);
    expect(controller.report?.description, 'baru');

    repository.error = const NetworkException();
    final old = controller.report;
    expect(await controller.refresh(), ReportMessages.loadFailed);
    expect(controller.report, same(old));
  });

  test('initial daftar loading lalu load success', () async {
    final initial = detailReport();
    final repository = FakeDetailRepository()..detail = detailReport();
    final controller = ReportDetailController(
      repository: repository,
      reportId: '1',
      initial: initial,
    );
    expect(controller.status, ReportDetailStatus.loading);
    expect(controller.report, same(initial));
    await controller.load();
    expect(controller.status, ReportDetailStatus.loaded);
  });

  test('respons usang diabaikan dan dispose tanpa notify', () async {
    var notifications = 0;
    final first = Completer<Report>();
    final repository = FakeDetailRepository()..completer = first;
    final controller = ReportDetailController(
      repository: repository,
      reportId: '1',
    );
    controller.addListener(() => notifications++);
    final firstLoad = controller.load();
    final beforeDispose = notifications;
    controller.dispose();
    first.complete(detailReport());
    await firstLoad;
    expect(controller.report, isNull);
    expect(notifications, beforeDispose);

    final staleRepository = FakeDetailRepository();
    final stale = ReportDetailController(
      repository: staleRepository,
      reportId: '1',
    );
    final staleLoad = stale.load();
    staleRepository.detail = detailReport(description: 'lama');
    await staleLoad;
  });
}
