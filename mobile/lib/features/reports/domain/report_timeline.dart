import 'entities/report.dart';
import 'entities/report_status.dart';

class TimelineStep {
  final ReportStatus status;
  final String title;
  final bool reached;
  final bool isCurrent;
  final DateTime? time;
  final String? note;

  const TimelineStep({
    required this.status,
    required this.title,
    required this.reached,
    required this.isCurrent,
    this.time,
    this.note,
  });
}

StatusHistoryEntry? _latestHistory(Report report, ReportStatus status) {
  StatusHistoryEntry? latest;
  for (final entry in report.statusHistory) {
    if (entry.newStatus != status) continue;
    if (latest == null || entry.createdAt.isAfter(latest.createdAt)) {
      latest = entry;
    }
  }
  return latest;
}

List<TimelineStep> buildTimeline(Report report) {
  if (report.status == ReportStatus.ditolak) {
    final waiting = _latestHistory(report, ReportStatus.menungguVerifikasi);
    final inProgress = _latestHistory(report, ReportStatus.diproses);
    final rejected = _latestHistory(report, ReportStatus.ditolak);
    final steps = <TimelineStep>[
      TimelineStep(
        status: ReportStatus.menungguVerifikasi,
        title: ReportStatus.menungguVerifikasi.label,
        reached: true,
        isCurrent: false,
        time: waiting?.createdAt ?? report.createdAt,
        note: waiting?.note,
      ),
    ];
    if (inProgress != null) {
      steps.add(
        TimelineStep(
          status: ReportStatus.diproses,
          title: ReportStatus.diproses.label,
          reached: true,
          isCurrent: false,
          time: inProgress.createdAt,
          note: inProgress.note,
        ),
      );
    }
    steps.add(
      TimelineStep(
        status: ReportStatus.ditolak,
        title: ReportStatus.ditolak.label,
        reached: true,
        isCurrent: true,
        time: rejected?.createdAt,
        note: rejected?.note ?? report.rejectionReason,
      ),
    );
    return steps;
  }

  const statuses = [
    ReportStatus.menungguVerifikasi,
    ReportStatus.diproses,
    ReportStatus.selesai,
  ];
  final reportOrder = switch (report.status) {
    ReportStatus.menungguVerifikasi => 0,
    ReportStatus.diproses => 1,
    ReportStatus.selesai => 2,
    ReportStatus.ditolak => -1,
  };
  return [
    for (var index = 0; index < statuses.length; index++)
      () {
        final status = statuses[index];
        final history = _latestHistory(report, status);
        final reached = index <= reportOrder;
        DateTime? time;
        String? note;
        if (reached) {
          time = history?.createdAt;
          note = history?.note;
          if (status == ReportStatus.menungguVerifikasi && history == null) {
            time = report.createdAt;
          }
        }
        return TimelineStep(
          status: status,
          title: status.label,
          reached: reached,
          isCurrent: index == reportOrder,
          time: time,
          note: note,
        );
      }(),
  ];
}
