import 'package:flutter/material.dart';

import '../../../../app/theme/warga_colors.dart';
import '../../../../app/theme/warga_text_styles.dart';
import '../../../../shared/widgets/load_error_view.dart';
import '../../../../shared/widgets/warga_header_wave.dart';
import '../providers/my_reports_controller.dart';
import '../widgets/my_reports_empty_state.dart';
import '../widgets/report_card.dart';
import '../widgets/report_card_skeleton.dart';
import '../widgets/report_status_filter_bar.dart';
import '../../domain/entities/report.dart';

typedef ReportDetailCallback = void Function(Report report);

class MyReportsPage extends StatefulWidget {
  const MyReportsPage({
    super.key,
    required this.controller,
    required this.onOpenDetail,
    required this.onCreateReport,
  });

  final MyReportsController controller;
  final ReportDetailCallback onOpenDetail;
  final VoidCallback onCreateReport;

  @override
  State<MyReportsPage> createState() => _MyReportsPageState();
}

class _MyReportsPageState extends State<MyReportsPage> {
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 200) {
      _loadMore();
    }
  }

  Future<void> _loadMore() async {
    final message = await widget.controller.loadMore();
    if (!mounted || message == null) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _refresh() async {
    final message = await widget.controller.refresh();
    if (!mounted || message == null) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        return Container(
          color: WargaColors.background,
          child: Stack(
            children: [
              const Positioned(top: 0, right: 0, child: WargaHeaderWave()),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(20, top + 24, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Laporan Saya',
                          style: WargaTextStyles.screenTitle.copyWith(
                            fontSize: 24,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Pantau perkembangan laporanmu',
                          style: WargaTextStyles.caption,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  ReportStatusFilterBar(
                    selected: widget.controller.filter,
                    onSelected: widget.controller.selectFilter,
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: RefreshIndicator(
                      color: WargaColors.primary,
                      onRefresh: _refresh,
                      child: _buildContent(),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildContent() {
    switch (widget.controller.status) {
      case MyReportsStatus.loading:
        return ListView.separated(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          itemCount: 3,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (_, _) => const ReportCardSkeleton(),
        );
      case MyReportsStatus.error:
        return SingleChildScrollView(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          child: SizedBox(
            height: MediaQuery.sizeOf(context).height * 0.55,
            child: LoadErrorView(
              message: widget.controller.errorMessage,
              onRetry: widget.controller.load,
            ),
          ),
        );
      case MyReportsStatus.loaded:
        if (widget.controller.isEmpty) {
          if (widget.controller.filter == null) {
            return SingleChildScrollView(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              child: SizedBox(
                height: MediaQuery.sizeOf(context).height * 0.55,
                child: MyReportsEmptyState(
                  onCreateReport: widget.onCreateReport,
                ),
              ),
            );
          }
          return SingleChildScrollView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            child: SizedBox(
              height: MediaQuery.sizeOf(context).height * 0.55,
              child: Center(
                child: Text(
                  'Tidak ada laporan dengan status ini',
                  style: WargaTextStyles.body,
                ),
              ),
            ),
          );
        }
        return ListView.separated(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          itemCount:
              widget.controller.items.length +
              (widget.controller.isLoadingMore ? 1 : 0),
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            if (index == widget.controller.items.length) {
              return const SizedBox(
                height: 40,
                child: Center(
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2.5),
                  ),
                ),
              );
            }
            final report = widget.controller.items[index];
            return ReportCard(
              report: report,
              onTap: () => widget.onOpenDetail(report),
            );
          },
        );
    }
  }
}
