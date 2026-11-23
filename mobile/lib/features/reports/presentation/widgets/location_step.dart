import 'package:flutter/material.dart';

import '../../../../app/theme/warga_colors.dart';
import '../../../../app/theme/warga_text_styles.dart';
import '../../../../shared/widgets/warga_buttons.dart';
import '../providers/create_report_controller.dart';
import 'location_mini_map.dart';

typedef LocationMiniMapBuilder = Widget Function(
  double latitude,
  double longitude,
);

class LocationStep extends StatelessWidget {
  const LocationStep({
    super.key,
    required this.controller,
    required this.onPick,
    this.miniMapBuilder,
  });

  final CreateReportController controller;
  final Future<void> Function() onPick;
  final LocationMiniMapBuilder? miniMapBuilder;

  @override
  Widget build(BuildContext context) {
    final location = controller.location;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        // ASUMSI judul langkah 3
        Text(
          'Di mana lokasinya?',
          style: WargaTextStyles.screenTitle.copyWith(fontSize: 24),
        ),
        const SizedBox(height: 16),
        if (location == null)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: WargaColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: WargaColors.divider),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: WargaColors.primary.withValues(alpha: 0.08),
                  ),
                  child: const Icon(
                    Icons.location_on_rounded,
                    size: 48,
                    color: WargaColors.primary,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Tentukan lokasi kerusakan',
                  style: WargaTextStyles.bodyStrong.copyWith(fontSize: 16),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                WargaPrimaryButton(
                  label: 'Pilih di Peta',
                  onPressed: () => onPick(),
                ),
              ],
            ),
          )
        else
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: WargaColors.surface,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                miniMapBuilder?.call(location.latitude, location.longitude) ??
                    LocationMiniMap(
                      latitude: location.latitude,
                      longitude: location.longitude,
                    ),
                const SizedBox(height: 12),
                Text(
                  location.address ??
                      '${location.latitude.toStringAsFixed(4)}, ${location.longitude.toStringAsFixed(4)}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: WargaTextStyles.body,
                ),
                TextButton(
                  onPressed: () => onPick(),
                  style: TextButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    alignment: Alignment.centerLeft,
                  ),
                  child: Text('Ubah lokasi', style: WargaTextStyles.link),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
