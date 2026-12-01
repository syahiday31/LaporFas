import 'package:flutter/material.dart';

import '../../../../app/theme/warga_colors.dart';
import '../../../../app/theme/warga_text_styles.dart';
import '../../../../shared/widgets/warga_buttons.dart';
import '../providers/create_report_controller.dart';
import '../providers/location_picker_controller.dart';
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
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: WargaColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: WargaColors.divider),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Tampilkan preview peta OpenStreetMap agar pengguna langsung melihat konteks peta.
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => onPick(),
                      child: Stack(
                        children: [
                          miniMapBuilder?.call(
                                LocationPickerController.defaultLatitude,
                                LocationPickerController.defaultLongitude,
                              ) ??
                              const LocationMiniMap(
                                latitude:
                                    LocationPickerController.defaultLatitude,
                                longitude:
                                    LocationPickerController.defaultLongitude,
                                height: 180,
                              ),
                          Positioned(
                            right: 10,
                            top: 10,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: WargaColors.surface.withValues(
                                  alpha: 0.92,
                                ),
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x1A000000),
                                    blurRadius: 6,
                                    offset: Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.open_in_full_rounded,
                                    size: 14,
                                    color: WargaColors.primary,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Buka peta',
                                    style: WargaTextStyles.caption.copyWith(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: WargaColors.primaryDark,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Tentukan lokasi kerusakan',
                  style: WargaTextStyles.bodyStrong.copyWith(fontSize: 16),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  'Geser pin pada peta ke titik fasilitas yang rusak',
                  style: WargaTextStyles.caption.copyWith(
                    color: WargaColors.textDark.withValues(alpha: 0.7),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                WargaPrimaryButton(
                  label: 'Pilih di Peta',
                  icon: Icons.map_outlined,
                  borderRadius: 24,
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
