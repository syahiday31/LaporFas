import 'package:flutter/material.dart';

import '../../../../app/theme/warga_colors.dart';
import '../../../../core/network/api_client.dart';
import '../../../../shared/widgets/warga_bottom_nav.dart';
import '../../../auth/domain/entities/auth_user.dart';
import '../../../auth/presentation/providers/auth_controller.dart';
import '../../reports_dependencies.dart';
import '../../domain/report_messages.dart';
import '../providers/my_reports_controller.dart';
import 'create_report_page.dart';
import 'my_reports_page.dart';
import 'report_detail_page.dart';
import '../../../profile/presentation/pages/profile_page.dart';

class WargaShellPage extends StatefulWidget {
  const WargaShellPage({
    super.key,
    required this.deps,
    required this.authController,
    required this.user,
    required this.apiClient,
  });

  final ReportsDependencies deps;
  final AuthController authController;
  final AuthUser user;
  final ApiClient apiClient;

  @override
  State<WargaShellPage> createState() => _WargaShellPageState();
}

class _WargaShellPageState extends State<WargaShellPage> {
  int _index = 0;
  late final MyReportsController _reports = MyReportsController(
    widget.deps.reports,
  )..load();

  @override
  void dispose() {
    _reports.dispose();
    super.dispose();
  }

  Future<void> _openCreate() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CreateReportPage(
          deps: widget.deps,
          onViewDetail: (context, report) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute<void>(
                builder: (_) => ReportDetailPage(
                  deps: widget.deps,
                  report: report,
                  onCreateReport: _openCreate,
                ),
              ),
            );
          },
        ),
      ),
    );
    if (!mounted) return;
    setState(() => _index = 0);
    await _reports.refresh();
  }

  void _onTap(int index) {
    if (index == 1) {
      _openCreate();
      return;
    }
    if (index == 0 || index == 2) {
      setState(() => _index = index);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: WargaColors.background,
      body: IndexedStack(
        index: _index,
        children: [
          MyReportsPage(
            controller: _reports,
            onOpenDetail: (report) {
              Navigator.of(context)
                  .push(
                    MaterialPageRoute<void>(
                      builder: (_) => ReportDetailPage(
                        deps: widget.deps,
                        report: report,
                        onCreateReport: _openCreate,
                      ),
                    ),
                  )
                  .then((_) => _reports.refresh());
            },
            onCreateReport: _openCreate,
          ),
          const SizedBox.shrink(),
          ProfilePage(
            user: widget.user,
            apiClient: widget.apiClient,
            onProfileUpdated: widget.authController.updateCurrentUser,
            onLogout: _logout,
          ),
        ],
      ),
      bottomNavigationBar: WargaBottomNav(currentIndex: _index, onTap: _onTap),
    );
  }

  Future<void> _logout() async {
    try {
      await widget.authController.logout();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text(ReportMessages.loadFailed)),
        );
      }
    }
  }
}
