import 'package:flutter/material.dart';

import '../../../../app/theme/warga_colors.dart';
import '../../../../core/network/api_client.dart';
import '../../../../shared/widgets/status_chip.dart';
import '../../../reports/domain/entities/report.dart';
import '../../../reports/domain/entities/report_status.dart';
import '../../../reports/presentation/widgets/location_mini_map.dart';

class AdminReportVerifyPage extends StatefulWidget {
  const AdminReportVerifyPage({
    super.key,
    required this.apiClient,
    required this.report,
    required this.onStatusChanged,
  });

  final ApiClient apiClient;
  final Report report;
  final Future<void> Function() onStatusChanged;

  @override
  State<AdminReportVerifyPage> createState() => _AdminReportVerifyPageState();
}

class _AdminReportVerifyPageState extends State<AdminReportVerifyPage> {
  late final Report report = widget.report;
  bool _saving = false;

  Future<void> _accept() => _updateStatus(ReportStatus.diproses);

  Future<void> _reject() async {
    final noteController = TextEditingController();
    final note = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Tolak Laporan'),
        content: TextField(
          controller: noteController,
          autofocus: true,
          minLines: 2,
          maxLines: 4,
          maxLength: 2000,
          decoration: const InputDecoration(
            labelText: 'Alasan penolakan',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              final value = noteController.text.trim();
              if (value.isEmpty) return;
              Navigator.pop(dialogContext, value);
            },
            child: const Text('Tolak'),
          ),
        ],
      ),
    );
    noteController.dispose();
    if (note == null || note.trim().isEmpty) return;
    await _updateStatus(ReportStatus.ditolak, note: note.trim());
  }

  Future<void> _updateStatus(ReportStatus status, {String? note}) async {
    setState(() => _saving = true);
    try {
      await widget.apiClient.put('admin/reports/${report.id}/status', {
        'status': status.apiValue,
        if (note != null) 'note': note,
      });
      await widget.onStatusChanged();
      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memperbarui laporan: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final canReview = report.status == ReportStatus.menungguVerifikasi;
    return Scaffold(
      backgroundColor: WargaColors.background,
      appBar: AppBar(
        backgroundColor: WargaColors.background,
        automaticallyImplyLeading: false,
        leading: IconButton(
          tooltip: 'Tutup detail',
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.close),
        ),
        title: const Text('Detail Laporan'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        children: [
          Row(
            children: [
              Expanded(child: StatusChip(status: report.status)),
              Text(
                _dateTime(report.createdAt),
                style: const TextStyle(fontSize: 10, color: Colors.blueGrey),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Foto laporan (${report.photos.length})',
                    style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF18365F))),
                const SizedBox(height: 8),
                _reportPhotos(report),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        report.category.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF18365F),
                        ),
                      ),
                    ),
                    Text(
                      _date(report.createdAt),
                      style: const TextStyle(
                        fontSize: 10,
                        color: Colors.blueGrey,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (report.latitude != 0 || report.longitude != 0)
                  LocationMiniMap(
                    latitude: report.latitude,
                    longitude: report.longitude,
                    height: 90,
                  )
                else
                  const _MapUnavailable(),
                const SizedBox(height: 8),
                Text(
                  report.address ?? 'Alamat tidak tersedia',
                  style: const TextStyle(fontSize: 11),
                ),
                const SizedBox(height: 8),
                Text(report.description, style: const TextStyle(fontSize: 12)),
                const SizedBox(height: 12),
                _reporterBlock(report),
                const SizedBox(height: 10),
                const Text(
                  'Periksa kelengkapan',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF18365F),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _check('Foto', report.photos.isNotEmpty),
                    _check(
                      'Lokasi GPS',
                      report.latitude != 0 || report.longitude != 0,
                    ),
                    _check('Deskripsi', report.description.trim().isNotEmpty),
                  ],
                ),
                if (report.status == ReportStatus.ditolak &&
                    report.rejectionReason != null) ...[
                  const SizedBox(height: 12),
                  Text('Alasan penolakan: ${report.rejectionReason}'),
                ],
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: canReview
          ? SafeArea(
              top: false,
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: Color(0xFFE0E6EF))),
                ),
                child: _saving
                    ? const SizedBox(
                        height: 48,
                        child: Center(child: CircularProgressIndicator()),
                      )
                    : Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: WargaColors.error,
                                side: const BorderSide(
                                  color: WargaColors.error,
                                ),
                                minimumSize: const Size.fromHeight(48),
                              ),
                              onPressed: _reject,
                              child: const Text('Tolak'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: WargaColors.primary,
                                minimumSize: const Size.fromHeight(48),
                              ),
                              onPressed: _accept,
                              child: const Text('Terima'),
                            ),
                          ),
                        ],
                      ),
              ),
            )
          : null,
    );
  }
}

Widget _reportPhotos(Report report) {
  if (report.photos.isEmpty) {
    return const _MapUnavailable(height: 100, icon: Icons.image_outlined);
  }
  return SizedBox(
    height: 100,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: report.photos.length,
      separatorBuilder: (_, _) => const SizedBox(width: 8),
      itemBuilder: (context, index) => ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.network(
          report.photos[index].url,
          width: 260,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => const _MapUnavailable(
            height: 100,
            icon: Icons.image_not_supported_outlined,
          ),
        ),
      ),
    ),
  );
}

Widget _reporterBlock(Report report) => Container(
  padding: const EdgeInsets.only(top: 8, bottom: 8),
  decoration: const BoxDecoration(
    border: Border.symmetric(horizontal: BorderSide(color: Color(0xFFE0E6EF))),
  ),
  child: Row(
    children: [
      CircleAvatar(
        radius: 17,
        backgroundColor: const Color(0xFFDDEBFC),
        child: Text(
          _initials(report.reporterName),
          style: const TextStyle(
            fontSize: 11,
            color: WargaColors.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              report.reporterName ?? 'Pengguna LaporFas',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
            Text(
              [
                report.reporterPhone,
                report.reporterEmail,
              ].where((value) => value?.isNotEmpty == true).join(' · '),
              style: const TextStyle(fontSize: 10, color: Colors.blueGrey),
            ),
          ],
        ),
      ),
    ],
  ),
);

Widget _check(String label, bool complete) => Container(
  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
  decoration: BoxDecoration(
    color: complete ? WargaColors.statusDoneBg : WargaColors.statusRejectedBg,
    borderRadius: BorderRadius.circular(20),
  ),
  child: Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(
        complete ? Icons.check_circle : Icons.cancel,
        size: 13,
        color: complete
            ? WargaColors.statusDoneFg
            : WargaColors.statusRejectedFg,
      ),
      const SizedBox(width: 4),
      Text(
        label,
        style: TextStyle(
          fontSize: 10,
          color: complete
              ? WargaColors.statusDoneFg
              : WargaColors.statusRejectedFg,
        ),
      ),
    ],
  ),
);

class _MapUnavailable extends StatelessWidget {
  const _MapUnavailable({
    this.height = 90,
    this.icon = Icons.location_off_outlined,
  });
  final double height;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    height: height,
    width: double.infinity,
    decoration: BoxDecoration(
      color: const Color(0xFFDCE8F6),
      borderRadius: BorderRadius.circular(12),
    ),
    alignment: Alignment.center,
    child: Icon(icon, color: const Color(0xFF526B91)),
  );
}

Widget _card({required Widget child}) => Container(
  padding: const EdgeInsets.all(14),
  decoration: BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(16),
    boxShadow: const [
      BoxShadow(color: Color(0x10000000), blurRadius: 10, offset: Offset(0, 2)),
    ],
  ),
  child: child,
);

String _initials(String? name) {
  final parts = (name ?? '').trim().split(RegExp(r'\s+'));
  if (parts.isEmpty || parts.first.isEmpty) return 'LF';
  return parts.take(2).map((part) => part[0].toUpperCase()).join();
}

String _date(DateTime date) => '${date.day} ${_month(date.month)} ${date.year}';

String _dateTime(DateTime date) =>
    '${_date(date)}, ${date.hour.toString().padLeft(2, '0')}.${date.minute.toString().padLeft(2, '0')}';

String _month(int month) => const [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
][month - 1];
