import 'package:flutter/material.dart';

import '../../../../app/theme/warga_colors.dart';
import '../../../../core/network/api_client.dart';
import '../../../../shared/widgets/status_chip.dart';
import '../../../reports/domain/entities/report.dart';
import '../../../reports/domain/entities/report_status.dart';
import 'admin_report_completion_page.dart';
import 'admin_report_verify_page.dart';

/// Halaman admin untuk dashboard dan pengelolaan daftar laporan.
class AdminPage extends StatefulWidget {
  const AdminPage({super.key, required this.apiClient, this.onLogout});

  final ApiClient apiClient;
  final Future<void> Function()? onLogout;

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  int _tab = 0;
  ReportStatus? _filter;
  String _query = '';
  bool _loading = true;
  String? _error;
  List<Report> _reports = const [];

  @override
  void initState() {
    super.initState();
    _loadReports();
  }

  Future<void> _loadReports() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      var page = PagedReports.fromJson(
        await widget.apiClient.get('admin/reports?page=1'),
      );
      final reports = [...page.items];
      while (page.hasMore) {
        page = PagedReports.fromJson(
          await widget.apiClient.get(
            'admin/reports?page=${page.currentPage + 1}',
          ),
        );
        reports.addAll(page.items);
      }
      if (!mounted) return;
      setState(() {
        _reports = reports;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.toString();
        _loading = false;
      });
    }
  }

  List<Report> get _visibleReports => _reports
      .where((report) => _filter == null || report.status == _filter)
      .where((report) {
        final query = _query.trim().toLowerCase();
        return query.isEmpty ||
            report.category.name.toLowerCase().contains(query) ||
            (report.address ?? '').toLowerCase().contains(query) ||
            report.description.toLowerCase().contains(query);
      })
      .toList();

  @override
  Widget build(BuildContext context) {
    final pages = [_dashboard(), _reportList(), _profile()];
    return Scaffold(
      backgroundColor: WargaColors.background,
      body: SafeArea(
        child: IndexedStack(index: _tab, children: pages),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (index) => setState(() => _tab = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view_rounded),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.description_outlined),
            selectedIcon: Icon(Icons.description),
            label: 'Laporan',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  Widget _dashboard() {
    return RefreshIndicator(
      onRefresh: _loadReports,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        children: [
          const _PageHeading(
            title: 'Dashboard',
            subtitle: 'Ringkasan laporan per status',
          ),
          const SizedBox(height: 20),
          if (_loading) const LinearProgressIndicator(),
          if (_error != null)
            _ErrorBox(message: _error!, onRetry: _loadReports),
          if (_error == null) ...[
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.55,
              children: ReportStatus.values
                  .map(
                    (status) => _StatusSummary(
                      status: status,
                      count: _reports.where((r) => r.status == status).length,
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Perlu diverifikasi',
                    style: TextStyle(
                      color: Color(0xFF18365F),
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => setState(() {
                    _tab = 1;
                    _filter = ReportStatus.menungguVerifikasi;
                  }),
                  child: const Text('Lihat semua'),
                ),
              ],
            ),
            ..._reports
                .where((r) => r.status == ReportStatus.menungguVerifikasi)
                .take(4)
                .map(
                  (report) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _ReportTile(
                      report: report,
                      onTap: () => _showDetail(report),
                    ),
                  ),
                ),
            if (_reports.isEmpty && !_loading)
              const _EmptyMessage(
                message: 'Belum ada laporan untuk ditampilkan.',
              ),
          ],
        ],
      ),
    );
  }

  Widget _reportList() {
    return RefreshIndicator(
      onRefresh: _loadReports,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        children: [
          const _PageHeading(
            title: 'Laporan Masuk',
            subtitle: 'Kelola semua laporan dari warga',
          ),
          const SizedBox(height: 18),
          TextField(
            onChanged: (value) => setState(() => _query = value),
            decoration: InputDecoration(
              hintText: 'Cari judul, kategori, atau alamat',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(28),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _FilterChip(
                label: 'Semua',
                selected: _filter == null,
                onTap: () => setState(() => _filter = null),
              ),
              ...ReportStatus.values.map(
                (status) => _FilterChip(
                  label: status.label,
                  selected: _filter == status,
                  onTap: () => setState(() => _filter = status),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (_loading) const LinearProgressIndicator(),
          if (_error != null)
            _ErrorBox(message: _error!, onRetry: _loadReports),
          if (_error == null && !_loading && _visibleReports.isEmpty)
            const _EmptyMessage(message: 'Tidak ada laporan pada status ini.'),
          ..._visibleReports.map(
            (report) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _ReportTile(
                report: report,
                onTap: () => _showDetail(report),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _profile() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
      children: [
        const _PageHeading(
          title: 'Profil Admin',
          subtitle: 'Akun pengelola LaporFas',
        ),
        const SizedBox(height: 28),
        const CircleAvatar(
          radius: 44,
          backgroundColor: Color(0xFFE6EEF9),
          child: Icon(Icons.person, size: 44, color: WargaColors.primary),
        ),
        const SizedBox(height: 12),
        const Text(
          'Admin',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Color(0xFF18365F),
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Administrator',
          textAlign: TextAlign.center,
          style: TextStyle(color: WargaColors.primary),
        ),
        const SizedBox(height: 24),
        _ProfileRow(
          icon: Icons.person_outline,
          label: 'Nama Lengkap',
          value: 'Admin LaporFas',
        ),
        _ProfileRow(
          icon: Icons.email_outlined,
          label: 'Email',
          value: 'admin@admin.com',
        ),
        if (widget.onLogout != null) ...[
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: widget.onLogout,
            icon: const Icon(Icons.logout),
            label: const Text('Keluar'),
          ),
        ],
      ],
    );
  }

  Future<void> _showDetail(Report report) async {
    try {
      final response = await widget.apiClient.get('admin/reports/${report.id}');
      final data = response['data'];
      if (data is! Map)
        throw const FormatException('Detail laporan tidak valid.');
      if (!mounted) return;
      await Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) {
            final detail = Report.fromJson(Map<String, dynamic>.from(data));
            if (detail.status == ReportStatus.diproses ||
                detail.status == ReportStatus.selesai) {
              return AdminReportCompletionPage(
                apiClient: widget.apiClient,
                report: detail,
                onStatusChanged: _loadReports,
              );
            }
            return AdminReportVerifyPage(
              apiClient: widget.apiClient,
              report: detail,
              onStatusChanged: _loadReports,
            );
          },
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memuat detail laporan: $error')),
      );
    }
  }
}

class _PageHeading extends StatelessWidget {
  const _PageHeading({required this.title, required this.subtitle});
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: const TextStyle(
          fontSize: 25,
          fontWeight: FontWeight.w700,
          color: Color(0xFF18365F),
        ),
      ),
      const SizedBox(height: 3),
      Text(
        subtitle,
        style: const TextStyle(fontSize: 12, color: Colors.blueGrey),
      ),
    ],
  );
}

class _StatusSummary extends StatelessWidget {
  const _StatusSummary({required this.status, required this.count});
  final ReportStatus status;
  final int count;

  @override
  Widget build(BuildContext context) {
    final (bg, fg, icon) = switch (status) {
      ReportStatus.menungguVerifikasi => (
        WargaColors.statusPendingBg,
        WargaColors.statusPendingFg,
        Icons.access_time,
      ),
      ReportStatus.diproses => (
        WargaColors.statusProgressBg,
        WargaColors.statusProgressFg,
        Icons.build,
      ),
      ReportStatus.selesai => (
        WargaColors.statusDoneBg,
        WargaColors.statusDoneFg,
        Icons.check_circle_outline,
      ),
      ReportStatus.ditolak => (
        WargaColors.statusRejectedBg,
        WargaColors.statusRejectedFg,
        Icons.cancel_outlined,
      ),
    };
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: bg,
            child: Icon(icon, size: 17, color: fg),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              '$count',
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.w700,
                color: Color(0xFF18365F),
              ),
            ),
          ),
          Text(
            status.label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: Color(0xFF18365F),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReportTile extends StatelessWidget {
  const _ReportTile({required this.report, required this.onTap});
  final Report report;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(15),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Padding(
        padding: const EdgeInsets.all(11),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(11),
              child: report.thumbnailUrl == null
                  ? const _PhotoPlaceholder(height: 62, width: 62)
                  : Image.network(
                      report.thumbnailUrl!,
                      width: 62,
                      height: 62,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) =>
                          const _PhotoPlaceholder(height: 62, width: 62),
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    report.category.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF18365F),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    report.address ?? 'Alamat tidak tersedia',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Colors.blueGrey,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _date(report.createdAt),
                          style: const TextStyle(
                            fontSize: 10,
                            color: Colors.blueGrey,
                          ),
                        ),
                      ),
                      StatusChip(status: report.status),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ChoiceChip(
    label: Text(label),
    selected: selected,
    onSelected: (_) => onTap(),
    selectedColor: WargaColors.primary,
    labelStyle: TextStyle(
      color: selected ? Colors.white : const Color(0xFF34435A),
      fontSize: 11,
    ),
    side: BorderSide(
      color: selected ? WargaColors.primary : const Color(0xFFD1D9E6),
    ),
    backgroundColor: Colors.transparent,
    showCheckmark: false,
  );
}

class _ErrorBox extends StatelessWidget {
  const _ErrorBox({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 16),
    child: Column(
      children: [
        Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(color: WargaColors.error),
        ),
        TextButton(onPressed: onRetry, child: const Text('Coba lagi')),
      ],
    ),
  );
}

class _EmptyMessage extends StatelessWidget {
  const _EmptyMessage({required this.message});
  final String message;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 38),
    child: Center(
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(color: Colors.blueGrey),
      ),
    ),
  );
}

class _ProfileRow extends StatelessWidget {
  const _ProfileRow({
    required this.icon,
    required this.label,
    required this.value,
  });
  final IconData icon;
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: const Color(0xFFDCE6F5)),
    ),
    child: Row(
      children: [
        Icon(icon, color: const Color(0xFF34435A)),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 11, color: Colors.blueGrey),
            ),
            const SizedBox(height: 3),
            Text(
              value,
              style: const TextStyle(fontSize: 14, color: Color(0xFF263445)),
            ),
          ],
        ),
      ],
    ),
  );
}

class _PhotoPlaceholder extends StatelessWidget {
  const _PhotoPlaceholder({required this.height, this.width});

  final double height;
  final double? width;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    color: const Color(0xFFD7E1F1),
    alignment: Alignment.center,
    child: const Icon(Icons.image_outlined, color: Color(0xFF526B91)),
  );
}

String _date(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')} ${_month(date.month)} ${date.year}';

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
