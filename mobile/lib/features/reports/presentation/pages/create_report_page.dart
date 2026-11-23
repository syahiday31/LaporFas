import 'package:flutter/material.dart';

import '../../../../app/theme/warga_colors.dart';
import '../../../../shared/widgets/warga_app_bar.dart';
import '../../../../shared/widgets/warga_dialog.dart';
import '../../../../shared/widgets/warga_snackbar.dart';
import '../../reports_dependencies.dart';
import '../providers/create_report_controller.dart';
import '../widgets/category_step.dart';
import '../widgets/photo_step.dart';
import '../widgets/report_step_actions.dart';
import '../widgets/report_stepper.dart';
import 'location_picker_page.dart';
import '../../domain/entities/location_selection.dart';
import '../../domain/report_messages.dart';
import '../../domain/entities/submit_result.dart';
import '../widgets/description_step.dart';
import '../widgets/location_step.dart';
import '../widgets/summary_step.dart';
import '../widgets/upload_progress_bar.dart';
import 'report_success_page.dart';

class CreateReportPage extends StatefulWidget {
  const CreateReportPage({
    super.key,
    required this.deps,
    required this.onViewDetail,
    this.miniMapBuilder,
  });

  final ReportsDependencies deps;
  final ViewReportDetail onViewDetail;
  final LocationMiniMapBuilder? miniMapBuilder;

  @override
  State<CreateReportPage> createState() => _CreateReportPageState();
}

class _CreateReportPageState extends State<CreateReportPage> {
  late final CreateReportController _controller = CreateReportController(
    reports: widget.deps.reports,
    drafts: widget.deps.drafts,
    images: widget.deps.images,
  )..init();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _requestCancel() async {
    if (_controller.isSubmitting) return;
    if (!_controller.hasInput) {
      if (mounted) Navigator.of(context).pop();
      return;
    }

    final continueEditing = await showWargaDialog(
      context,
      title: 'Batalkan laporan?',
      message: 'Isianmu akan dihapus.',
      primaryLabel: 'Lanjut Mengisi',
      secondaryLabel: 'Batalkan',
    );
    if (!mounted) return;
    if (!continueEditing) {
      await _controller.discardAll();
      if (!mounted) return;
      Navigator.of(context).pop();
    }
  }

  void _onBack() {
    if (_controller.isSubmitting) return;
    if (!_controller.back()) {
      _requestCancel();
    }
  }

  void _showPhotoMessage(String message) {
    if (!mounted) return;
    showWargaSnackBar(context, message);
  }

  Future<void> _pickLocation() async {
    final result = await Navigator.push<LocationSelection>(
      context,
      MaterialPageRoute(
        builder: (_) => LocationPickerPage(
          location: widget.deps.location,
          initial: _controller.location,
        ),
      ),
    );
    if (!mounted) return;
    if (result != null) {
      final valid = _controller.setLocation(result);
      if (!valid) {
        showWargaSnackBar(context, ReportMessages.outsideIndonesia);
      }
    }
  }

  Future<void> _submit() async {
    final result = await _controller.submit();
    if (!mounted) return;

    switch (result.outcome) {
      case SubmitOutcome.success:
        Navigator.pushReplacement(
          context,
          MaterialPageRoute<void>(
            builder: (_) => ReportSuccessPage(
              report: result.report!,
              onViewDetail: widget.onViewDetail,
            ),
          ),
        );
        break;
      case SubmitOutcome.invalid:
      case SubmitOutcome.failed:
        showWargaSnackBar(context, result.message ?? ReportMessages.loadFailed);
        break;
      case SubmitOutcome.noInternet:
        await showWargaDialog(
          context,
          message: ReportMessages.noInternetSavedDialog,
          primaryLabel: 'Mengerti',
        );
        if (!mounted) return;
        Navigator.of(context).pop();
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _onBack();
      },
      child: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
          return Scaffold(
            backgroundColor: WargaColors.background,
            appBar: WargaAppBar(
              title: 'Buat Laporan',
              leadingIcon: Icons.close_rounded,
              leadingTooltip: 'Tutup',
              onBack: _requestCancel,
            ),
            body: Column(
              children: [
                if (_controller.currentStep <= 3)
                  ReportStepper(currentStep: _controller.currentStep),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: KeyedSubtree(
                      key: ValueKey(_controller.currentStep),
                      child: _buildStep(),
                    ),
                  ),
                ),
                ReportStepActions(
                  onBack: _controller.isSubmitting ? () {} : _onBack,
                  onNext: _controller.isSubmitting
                      ? null
                      : _controller.currentStep == 3
                      ? (_controller.isCurrentStepValid
                            ? () => _controller.next()
                            : null)
                      : _controller.currentStep ==
                            CreateReportController.summaryStep
                      ? (_controller.hasSummaryIssues ? null : _submit)
                      : (_controller.currentStep < 3 &&
                                _controller.isCurrentStepValid
                            ? () => _controller.next()
                            : null),
                  nextLabel:
                      _controller.currentStep ==
                          CreateReportController.summaryStep
                      ? 'Kirim Laporan'
                      : 'Lanjut',
                  nextLoading: _controller.isSubmitting,
                  nextLoadingLabel: 'Mengirim...',
                  backEnabled: !_controller.isSubmitting,
                  top: _controller.isSubmitting
                      ? UploadProgressBar(
                          current: _controller.uploadingPhotoIndex
                              .clamp(1, _controller.photoPaths.length)
                              .toInt(),
                          total: _controller.photoPaths.length,
                          value: _controller.uploadProgress,
                        )
                      : null,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStep() {
    switch (_controller.currentStep) {
      case 0:
        return CategoryStep(controller: _controller);
      case 1:
        return PhotoStep(controller: _controller, onMessage: _showPhotoMessage);
      case 2:
        return LocationStep(
          controller: _controller,
          onPick: _pickLocation,
          miniMapBuilder: widget.miniMapBuilder,
        );
      case 3:
        return DescriptionStep(controller: _controller);
      case CreateReportController.summaryStep:
        return SummaryStep(
          controller: _controller,
          miniMapBuilder: widget.miniMapBuilder == null
              ? null
              : (lat, lng) => widget.miniMapBuilder!(lat, lng),
        );
      default:
        return const SizedBox.shrink();
    }
  }
}
