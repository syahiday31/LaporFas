import '../../domain/entities/create_report_input.dart';
import '../../domain/entities/report.dart';
import '../../domain/entities/report_category.dart';
import '../../domain/entities/report_status.dart';
import '../../domain/repositories/report_repository.dart';
import '../datasources/report_remote_data_source.dart';

class ReportRepositoryImpl implements ReportRepository {
  ReportRepositoryImpl(this.remote);

  final ReportRemoteDataSource remote;

  @override
  Future<List<ReportCategory>> getCategories() => remote.fetchCategories();

  @override
  Future<PagedReports> getReports({ReportStatus? status, int page = 1}) {
    return remote.fetchReports(status: status?.apiValue, page: page);
  }

  @override
  Future<Report> getReportDetail(String id) => remote.fetchReport(id);

  @override
  Future<Report> createReport(
    CreateReportInput input, {
    void Function(int sent, int total)? onProgress,
  }) {
    return remote.createReport(input, onProgress: onProgress);
  }
}
