import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../../app/theme/warga_colors.dart';
import 'map_pin.dart';

class LocationMiniMap extends StatelessWidget {
  const LocationMiniMap({
    super.key,
    required this.latitude,
    required this.longitude,
    this.height = 140,
  });

  final double latitude;
  final double longitude;
  final double height;

  @override
  Widget build(BuildContext context) {
    final center = LatLng(latitude, longitude);
    return IgnorePointer(
      child: ExcludeSemantics(
        child: Semantics(
          label: 'Peta lokasi laporan',
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              height: height,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  FlutterMap(
                    options: MapOptions(
                      initialCenter: center,
                      initialZoom: 16,
                      initialRotation: 0,
                      interactionOptions: const InteractionOptions(
                        flags: InteractiveFlag.none,
                      ),
                    ),
                    children: [
                      TileLayer(
                        urlTemplate:
                            'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.example.mobile',
                      ),
                      const SimpleAttributionWidget(
                        source: Text('© OpenStreetMap contributors'),
                        backgroundColor: WargaColors.surface,
                        alignment: Alignment.bottomLeft,
                      ),
                    ],
                  ),
                  Transform.translate(
                    offset: const Offset(0, -28),
                    child: const MapPin(lifted: false, scale: 0.6),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
