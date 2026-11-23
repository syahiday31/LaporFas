import 'report.dart';

enum ReportSection { category, photos, location, description }

enum SubmitOutcome { success, invalid, noInternet, failed }

class SubmitResult {
  final SubmitOutcome outcome;
  final String? message;
  final Report? report;

  const SubmitResult({required this.outcome, this.message, this.report});

  const SubmitResult.success(this.report)
    : outcome = SubmitOutcome.success,
      message = null;

  const SubmitResult.invalid(this.message)
    : outcome = SubmitOutcome.invalid,
      report = null;

  const SubmitResult.noInternet(this.message)
    : outcome = SubmitOutcome.noInternet,
      report = null;

  const SubmitResult.failed(this.message)
    : outcome = SubmitOutcome.failed,
      report = null;
}
