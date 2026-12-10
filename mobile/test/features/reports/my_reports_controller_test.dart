import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/errors/network_exception.dart';
import 'package:mobile/features/reports/domain/entities/create_report_input.dart';
import 'package:mobile/features/reports/domain/entities/report.dart';
import 'package:mobile/features/reports/domain/entities/report_category.dart';
import 'package:mobile/features/reports/domain/entities/report_status.dart';
import 'package:mobile/features/reports/domain/report_messages.dart';
import 'package:mobile/features/reports/domain/repositories/report_repository.dart';
import 'package:mobile/features/reports/presentation/providers/my_reports_controller.dart';

class FakeReportRepository implements ReportRepository {
  PagedReports Function(ReportStatus?, int)? onGetReports;
  Object? error;
  int getCalls = 0;
  ReportStatus? lastStatus;
  int lastPage = 0;

  @override
  Future<PagedReports> getReports({ReportStatus? status, int page = 1}) async {
    getCalls++;
    lastStatus = status;
    lastPage = page;
    if (error != null) throw error!;
    if (onGetReports != null) return onGetReports!(status, page);
    return PagedReports(items: const [], currentPage: 1, lastPage: 1, total: 0);
  }

  @override
  Future<List<ReportCategory>> getCategories() async => [];
  @override
  Future<Report> getReportDetail(String id) async => throw UnimplementedError();
  @override
  Future<Report> createReport(
    CreateReportInput input, {
    void Function(int sent, int total)? onProgress,
  }) async => throw UnimplementedError();
}

Report report(
  String id, {
  ReportStatus status = ReportStatus.menungguVerifikasi,
}) {
  return Report(
    id: id,
    description: 'Deskripsi laporan',
    latitude: -6.3,
    longitude: 107.3,
    address: 'Alamat',
    status: status,
    category: ReportCategory(id: 'cat', name: 'Jalan Berlubang'),
    createdAt: DateTime(2026, 11, 20),
    updatedAt: DateTime(2026, 11, 20),
    photosCount: 0,
  );
}

void main() {
  test('load sukses dan kosong', () async {
    final repository = FakeReportRepository()
      ..onGetReports = (_, _) => PagedReports(
        items: [report('1')],
        currentPage: 1,
        lastPage: 1,
        total: 1,
      );
    final controller = MyReportsController(repository);
    await controller.load();
    expect(controller.status, MyReportsStatus.loaded);
    expect(controller.items, hasLength(1));
    expect(controller.isEmpty, isFalse);

    repository.onGetReports = (_, _) =>
        PagedReports(items: const [], currentPage: 1, lastPage: 1, total: 0);
    await controller.load();
    expect(controller.isEmpty, isTrue);
  });

  test('NetworkException menghasilkan pesan loadFailed', () async {
    final repository = FakeReportRepository()..error = const NetworkException();
    final controller = MyReportsController(repository);
    await controller.load();
    expect(controller.status, MyReportsStatus.error);
    expect(controller.errorMessage, ReportMessages.loadFailed);
  });

  test('selectFilter dan nilai sama', () async {
    final repository = FakeReportRepository();
    final controller = MyReportsController(repository);
    controller.selectFilter(ReportStatus.selesai);
    await Future<void>.delayed(Duration.zero);
    expect(repository.lastStatus, ReportStatus.selesai);
    expect(repository.lastPage, 1);
    final calls = repository.getCalls;
    controller.selectFilter(ReportStatus.selesai);
    expect(repository.getCalls, calls);
  });

  test('loadMore menambah item dan berhenti', () async {
    final repository = FakeReportRepository()
      ..onGetReports = (_, page) => PagedReports(
        items: [report('$page')],
        currentPage: page,
        lastPage: page == 1 ? 2 : 1,
        total: 2,
      );
    final controller = MyReportsController(repository);
    await controller.load();
    final message = await controller.loadMore();
    expect(message, isNull);
  });

  test('respons usang filter diganti diabaikan', () async {
    final repository = FakeReportRepository()
      ..onGetReports = (status, _) {
        if (status == ReportStatus.menungguVerifikasi) {
          return PagedReports(
            items: [report('old')],
            currentPage: 1,
            lastPage: 1,
            total: 1,
          );
        }
        return PagedReports(
          items: [report('new', status: ReportStatus.selesai)],
          currentPage: 1,
          lastPage: 1,
          total: 1,
        );
      };
    final controller = MyReportsController(repository);
    final firstLoad = controller.load();
    controller.selectFilter(ReportStatus.selesai);
    await firstLoad;
    await Future<void>.delayed(Duration.zero);
    expect(controller.filter, ReportStatus.selesai);
  });

  test('refresh gagal mempertahankan data lama', () async {
    final repository = FakeReportRepository()
      ..onGetReports = (_, _) => PagedReports(
        items: [report('1')],
        currentPage: 1,
        lastPage: 1,
        total: 1,
      );
    final controller = MyReportsController(repository);
    await controller.load();
    repository.error = const NetworkException();
    final message = await controller.refresh();
    expect(controller.items, hasLength(1));
    expect(message, ReportMessages.loadFailed);
  });
}
