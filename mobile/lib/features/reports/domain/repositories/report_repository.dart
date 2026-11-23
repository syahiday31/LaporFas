import '../entities/create_report_input.dart';
import '../entities/report.dart';
import '../entities/report_category.dart';
import '../entities/report_status.dart';

abstract interface class ReportRepository {
  Future<List<ReportCategory>> getCategories();
  Future<PagedReports> getReports({ReportStatus? status, int page = 1});
  Future<Report> getReportDetail(String id);
  Future<Report> createReport(
    CreateReportInput input, {
    void Function(int sent, int total)? onProgress,
  });
}
