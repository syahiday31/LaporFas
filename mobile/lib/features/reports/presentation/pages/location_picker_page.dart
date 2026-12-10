import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../../app/theme/warga_colors.dart';
import '../../../../app/theme/warga_text_styles.dart';
import '../../../../shared/widgets/warga_app_bar.dart';
import '../../../../shared/widgets/warga_buttons.dart';
import '../../../../shared/widgets/warga_dialog.dart';
import '../../../../shared/widgets/warga_snackbar.dart';
import '../../data/services/location_service.dart';
import '../../domain/entities/location_selection.dart';
import '../../domain/report_messages.dart';
import '../providers/location_picker_controller.dart';
import '../widgets/location_unavailable_banner.dart';
import '../widgets/map_pin.dart';

class LocationMapCallbacks {
  const LocationMapCallbacks({
    required this.onMoved,
    required this.onMoveStart,
    required this.onMoveEnd,
    required this.onTileError,
  });

  final void Function(double lat, double lng) onMoved;
  final VoidCallback onMoveStart;
  final VoidCallback onMoveEnd;
  final VoidCallback onTileError;
}

typedef LocationMapBuilder = Widget Function(
  BuildContext context,
  LocationPickerController controller,
  LocationMapCallbacks callbacks,
);

class LocationPickerPage extends StatefulWidget {
  const LocationPickerPage({
    super.key,
    required this.location,
    this.initial,
    this.mapBuilder,
  });

  final LocationService location;
  final LocationSelection? initial;
  final LocationMapBuilder? mapBuilder;

  @override
  State<LocationPickerPage> createState() => _LocationPickerPageState();
}

class _LocationPickerPageState extends State<LocationPickerPage> {
  late final LocationPickerController _controller = LocationPickerController(
    location: widget.location,
    initial: widget.initial,
  );
  final MapController _mapController = MapController();
  final TextEditingController _addressController = TextEditingController();
  bool _lifted = false;
  bool _outsideSnapped = false;
  int _tileErrors = 0;
  Key _mapKey = UniqueKey();
  int _lastCenterVersion = 0;

  @override
  void initState() {
    super.initState();
    _addressController.text = _controller.address;
    _controller.addListener(_syncController);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final action = await _controller.begin();
      if (!mounted) return;
      if (action == LocationStartAction.askPermission) {
        await _askPermission();
      }
    });
  }

  @override
  void dispose() {
    _controller.removeListener(_syncController);
    _controller.dispose();
    _addressController.dispose();
    super.dispose();
  }

  void _syncController() {
    if (!mounted) return;
    if (_addressController.text != _controller.address &&
        _addressController.selection.baseOffset >= 0) {
      _addressController.text = _controller.address;
      _addressController.selection = TextSelection.collapsed(
        offset: _addressController.text.length,
      );
    }
    if (_controller.centerVersion != _lastCenterVersion) {
      _lastCenterVersion = _controller.centerVersion;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        try {
          _mapController.move(
            LatLng(_controller.latitude, _controller.longitude),
            17,
          );
        } catch (_) {}
      });
    }
    if (_controller.isOutsideIndonesia && !_outsideSnapped) {
      _outsideSnapped = true;
      showWargaSnackBar(context, ReportMessages.outsideIndonesia);
    } else if (!_controller.isOutsideIndonesia) {
      _outsideSnapped = false;
    }
    setState(() {});
  }

  Future<void> _askPermission() async {
    final allowed = await showWargaDialog(
      context,
      message: 'LaporFas membutuhkan lokasi untuk menandai tempat kerusakan',
      primaryLabel: 'Izinkan',
      secondaryLabel: 'Nanti',
    );
    if (!mounted) return;
    await _controller.onPermissionDialogResult(allowed);
  }

  Future<void> _useMyLocation() async {
    final action = await _controller.useMyLocation();
    if (!mounted) return;
    if (action == LocationStartAction.askPermission) {
      await _askPermission();
    }
  }

  void _onMoved(double lat, double lng) {
    if ((_controller.latitude - lat).abs() < 1e-7 &&
        (_controller.longitude - lng).abs() < 1e-7) {
      return;
    }
    _controller.onMapMoved(lat, lng);
  }

  void _onTileError() {
    _tileErrors++;
    if (_tileErrors >= 4) setState(() {});
  }

  void _retryMap() {
    setState(() {
      _tileErrors = 0;
      _mapKey = UniqueKey();
    });
  }

  @override
  Widget build(BuildContext context) {
    final callbacks = LocationMapCallbacks(
      onMoved: _onMoved,
      onMoveStart: () => setState(() => _lifted = true),
      onMoveEnd: () => setState(() => _lifted = false),
      onTileError: _onTileError,
    );

    return Scaffold(
      backgroundColor: WargaColors.background,
      appBar: const WargaAppBar(title: 'Pilih Lokasi'),
      body: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                KeyedSubtree(
                  key: _mapKey,
                  child:
                      widget.mapBuilder?.call(
                        context,
                        _controller,
                        callbacks,
                      ) ??
                      _DefaultLocationMap(
                        controller: _controller,
                        mapController: _mapController,
                        callbacks: callbacks,
                        onTileError: _onTileError,
                      ),
                ),
                Positioned.fill(
                  child: Center(
                    child: Transform.translate(
                      offset: const Offset(0, -28),
                      child: MapPin(lifted: _lifted),
                    ),
                  ),
                ),
                if (_controller.showUnavailableBanner)
                  const Positioned(
                    top: 12,
                    left: 16,
                    right: 16,
                    child: LocationUnavailableBanner(),
                  ),
                Positioned(
                  right: 16,
                  bottom: 16,
                  child: Material(
                    elevation: 3,
                    shape: const CircleBorder(),
                    color: WargaColors.surface,
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: _useMyLocation,
                      child: SizedBox(
                        width: 48,
                        height: 48,
                        child: Center(
                          child: _controller.phase == LocatePhase.locating
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    color: WargaColors.primary,
                                  ),
                                )
                              : Tooltip(
                                  message: 'Gunakan lokasi saya',
                                  child: const Icon(
                                    Icons.my_location_rounded,
                                    color: WargaColors.primary,
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ),
                ),
                if (_tileErrors >= 4)
                  Container(
                    color: WargaColors.surfaceMuted,
                    alignment: Alignment.center,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Peta belum termuat', style: WargaTextStyles.body),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: 200,
                          child: WargaPrimaryButton(
                            label: 'Coba Lagi',
                            onPressed: _retryMap,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(
              20,
              20,
              20,
              20 + MediaQuery.paddingOf(context).bottom,
            ),
            decoration: const BoxDecoration(
              color: WargaColors.surface,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              boxShadow: [
                BoxShadow(
                  color: Color(0x14000000),
                  blurRadius: 12,
                  offset: Offset(0, -2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Alamat',
                  style: WargaTextStyles.bodyStrong.copyWith(fontSize: 16),
                ),
                const SizedBox(height: 8),
                if (_controller.isGeocoding)
                  SizedBox(
                    width: double.infinity,
                    child: Container(
                      height: 72,
                      decoration: BoxDecoration(
                        color: WargaColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: WargaColors.primary),
                      ),
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _AddressSkeleton(width: 220),
                          const SizedBox(height: 10),
                          _AddressSkeleton(width: 140),
                        ],
                      ),
                    ),
                  )
                else
                  SizedBox(
                    width: double.infinity,
                    child: TextField(
                      controller: _addressController,
                      onChanged: _controller.setAddress,
                      minLines: 1,
                      maxLines: 3,
                      maxLength: 500,
                      buildCounter: (
                        context, {
                        required currentLength,
                        required isFocused,
                        required maxLength,
                      }) => null,
                      style: WargaTextStyles.body,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: WargaColors.surface,
                        contentPadding: const EdgeInsets.all(12),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: WargaColors.primary,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: WargaColors.primary,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: WargaColors.primary,
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      size: 16,
                      color: WargaColors.textDark.withValues(alpha: 0.7),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${_controller.latitude.toStringAsFixed(4)}, ${_controller.longitude.toStringAsFixed(4)}',
                      style: WargaTextStyles.caption.copyWith(
                        color: WargaColors.textDark.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                WargaPrimaryButton(
                  label: 'Konfirmasi Lokasi',
                  onPressed: _controller.canConfirm
                      ? () => Navigator.pop(context, _controller.confirm())
                      : null,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AddressSkeleton extends StatelessWidget {
  const _AddressSkeleton({required this.width});

  final double width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: 14,
      decoration: BoxDecoration(
        color: WargaColors.surfaceMuted,
        borderRadius: BorderRadius.circular(7),
      ),
    );
  }
}

class _DefaultLocationMap extends StatelessWidget {
  const _DefaultLocationMap({
    required this.controller,
    required this.mapController,
    required this.callbacks,
    required this.onTileError,
  });

  final LocationPickerController controller;
  final MapController mapController;
  final LocationMapCallbacks callbacks;
  final VoidCallback onTileError;

  @override
  Widget build(BuildContext context) {
    return FlutterMap(
      mapController: mapController,
      options: MapOptions(
        initialCenter: LatLng(controller.latitude, controller.longitude),
        initialZoom: 17,
        initialRotation: 0,
        minZoom: 5,
        maxZoom: 19,
        interactionOptions: const InteractionOptions(
          flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
        ),
        onMapEvent: (event) {
          if (event is MapEventMoveStart) {
            callbacks.onMoveStart();
          } else if (event is MapEventMoveEnd) {
            callbacks.onMoveEnd();
          }
        },
        onPositionChanged: (camera, hasGesture) {
          if (hasGesture) {
            callbacks.onMoved(camera.center.latitude, camera.center.longitude);
          }
        },
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.example.mobile',
          errorTileCallback: (_, _, _) => onTileError(),
        ),
        const SimpleAttributionWidget(
          source: Text('© OpenStreetMap contributors'),
          backgroundColor: WargaColors.surface,
          alignment: Alignment.bottomLeft,
        ),
      ],
    );
  }
}
