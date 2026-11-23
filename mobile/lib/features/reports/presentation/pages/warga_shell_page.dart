import 'package:flutter/material.dart';

import '../../../../app/theme/warga_colors.dart';
import '../../../../app/theme/warga_text_styles.dart';
import '../../../../shared/widgets/warga_bottom_nav.dart';
import '../../../../shared/widgets/warga_buttons.dart';
import '../../../auth/domain/entities/auth_user.dart';
import '../../../auth/presentation/providers/auth_controller.dart';
import '../../reports_dependencies.dart';
import '../../domain/report_messages.dart';
import '../providers/my_reports_controller.dart';
import 'create_report_page.dart';
import 'my_reports_page.dart';
import 'report_detail_page.dart';

class WargaShellPage extends StatefulWidget {
  const WargaShellPage({
    super.key,
    required this.deps,
    required this.authController,
    required this.user,
  });

  final ReportsDependencies deps;
  final AuthController authController;
  final AuthUser user;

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
          // TODO(Nazla): ganti dengan halaman Profil
          _ProfileTab(user: widget.user, authController: widget.authController),
        ],
      ),
      bottomNavigationBar: WargaBottomNav(currentIndex: _index, onTap: _onTap),
    );
  }
}

class _ProfileTab extends StatelessWidget {
  const _ProfileTab({required this.user, required this.authController});

  final AuthUser user;
  final AuthController authController;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              Text(user.fullName, style: WargaTextStyles.bodyStrong),
              const SizedBox(height: 4),
              Text(user.email, style: WargaTextStyles.body),
              const SizedBox(height: 20),
              WargaSecondaryButton(
                label: 'Keluar',
                onPressed: () async {
                  try {
                    await authController.logout();
                  } catch (_) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(ReportMessages.loadFailed),
                        ),
                      );
                    }
                  }
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}
