import 'package:flutter/material.dart';

import '../../../../app/theme/warga_colors.dart';
import '../../../../core/network/api_client.dart';
import '../../../../shared/widgets/load_error_view.dart';
import '../../../auth/domain/entities/auth_user.dart';
import '../../../auth/presentation/providers/auth_controller.dart';
import '../../domain/report_messages.dart';
import '../../reports_dependencies.dart';
import 'warga_shell_page.dart';

class WargaGate extends StatefulWidget {
  const WargaGate({
    super.key,
    required this.controller,
    required this.user,
    required this.apiClient,
  });

  final AuthController controller;
  final AuthUser user;
  final ApiClient apiClient;

  @override
  State<WargaGate> createState() => _WargaGateState();
}

class _WargaGateState extends State<WargaGate> {
  late Future<ReportsDependencies> _dependencies;

  @override
  void initState() {
    super.initState();
    _dependencies = ReportsDependencies.create(
      apiClient: widget.apiClient,
      userId: widget.user.id,
    );
  }

  void _retry() {
    setState(() {
      _dependencies = ReportsDependencies.create(
        apiClient: widget.apiClient,
        userId: widget.user.id,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<ReportsDependencies>(
      future: _dependencies,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            backgroundColor: WargaColors.background,
            body: Center(
              child: CircularProgressIndicator(color: WargaColors.primary),
            ),
          );
        }
        if (snapshot.hasError || !snapshot.hasData) {
          return Scaffold(
            backgroundColor: WargaColors.background,
            body: LoadErrorView(
              message: ReportMessages.loadFailed,
              onRetry: _retry,
            ),
          );
        }
        return WargaShellPage(
          deps: snapshot.data!,
          authController: widget.controller,
          user: widget.user,
          apiClient: widget.apiClient,
        );
      },
    );
  }
}
