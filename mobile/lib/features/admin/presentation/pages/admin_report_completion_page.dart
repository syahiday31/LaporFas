import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import '../../../../app/theme/warga_colors.dart';
import '../../../../core/network/api_client.dart';
import '../../../../shared/widgets/status_chip.dart';
import '../../../reports/data/services/image_service.dart';
import '../../../reports/domain/entities/report.dart';
import '../../../reports/domain/entities/report_status.dart';

class AdminReportCompletionPage extends StatefulWidget {
  const AdminReportCompletionPage({
    super.key,
    required this.apiClient,
    required this.report,
    required this.onStatusChanged,
  });

  final ApiClient apiClient;
  final Report report;
  final Future<void> Function() onStatusChanged;

  @override
  State<AdminReportCompletionPage> createState() =>
      _AdminReportCompletionPageState();
}

class _AdminReportCompletionPageState extends State<AdminReportCompletionPage> {
  final _imageService = ImageService();
  late final _noteController = TextEditingController(
    text: widget.report.completionNote ?? '',
  );
  late Report _report = widget.report;
  final List<String> _newPhotoPaths = [];
  bool _picking = false;
  bool _saving = false;

  bool get _isProcessing => _report.status == ReportStatus.diproses;

  @override
  void dispose() {
    _noteController.dispose();
    unawaited(_imageService.discard(_newPhotoPaths));
    super.dispose();
  }

  Future<void> _pickPhotos() async {
    final remaining =
        3 - _report.completionPhotos.length - _newPhotoPaths.length;
    if (remaining <= 0) return;
    setState(() => _picking = true);
    try {
      final picked = await _imageService.pickFromGallery(maxCount: remaining);
      for (final source in picked) {
        if (!mounted) break;
        try {
          _newPhotoPaths.add(await _imageService.processPhoto(source));
        } on PhotoException catch (error) {
          if (mounted) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(error.message)));
          }
        }
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyiapkan foto: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  Future<void> _takePhoto() async {
    final remaining =
        3 - _report.completionPhotos.length - _newPhotoPaths.length;
    if (remaining <= 0 || _picking) return;
    setState(() => _picking = true);
    try {
      final source = await _imageService.takePhoto();
      if (source == null || !mounted) return;
      _newPhotoPaths.add(await _imageService.processPhoto(source));
    } on PhotoException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  Future<void> _removePhoto(int index) async {
    final path = _newPhotoPaths.removeAt(index);
    await _imageService.discard([path]);
    if (mounted) setState(() {});
  }

  Future<void> _complete() async {
    final note = _noteController.text.trim();
    if (note.length < 3 || _newPhotoPaths.isEmpty) return;

    setState(() => _saving = true);
    String? dummyPhotoPath;
    try {
      dummyPhotoPath = await _writeDummyPixel();
      final response = await widget.apiClient.postMultipart(
        'admin/reports/${_report.id}/complete',
        fields: {'note': note},
        // Endpoint ini masih meminta foto. Hanya dummy yang dikirim;
        // foto yang dipilih admin tetap lokal.
        files: [MapEntry<String, String>('photos[]', dummyPhotoPath)],
      );
      final data = response['data'];
      if (data is! Map) {
        throw const FormatException('Data laporan tidak valid.');
      }
      await _imageService.discard(_newPhotoPaths);
      _newPhotoPaths.clear();
      if (!mounted) return;
      setState(() {
        _report = Report.fromJson(Map<String, dynamic>.from(data));
        _saving = false;
      });
      await widget.onStatusChanged();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Laporan ditandai selesai.')),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyelesaikan laporan: $error')),
      );
    } finally {
      if (dummyPhotoPath != null) {
        await _imageService.discard([dummyPhotoPath]);
      }
    }
  }

  Future<String> _writeDummyPixel() async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, const Rect.fromLTWH(0, 0, 1, 1));
    canvas.drawColor(const Color(0xFFB9C9E0), BlendMode.src);
    final picture = recorder.endRecording();
    final image = await picture.toImage(1, 1);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    if (bytes == null) throw const FormatException('Foto dummy gagal dibuat.');

    final directory = await getTemporaryDirectory();
    final path =
        '${directory.path}/laporfas_dummy_${DateTime.now().microsecondsSinceEpoch}.png';
    await File(path).writeAsBytes(bytes.buffer.asUint8List());
    return path;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: WargaColors.background,
      appBar: AppBar(
        backgroundColor: WargaColors.background,
        automaticallyImplyLeading: false,
        leading: IconButton(
          tooltip: 'Tutup detail',
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.close),
        ),
        title: const Text('Detail Laporan'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        children: [
          Row(
            children: [
              Expanded(child: StatusChip(status: _report.status)),
              Text(
                'Diperbarui ${_dateTime(_report.updatedAt)}',
                style: const TextStyle(fontSize: 10, color: Colors.blueGrey),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _summaryCard(),
          const SizedBox(height: 12),
          _progressCard(),
          const SizedBox(height: 12),
          _proofAndNoteCard(),
        ],
      ),
      bottomNavigationBar: _isProcessing
          ? SafeArea(
              top: false,
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: Color(0xFFE0E6EF))),
                ),
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: WargaColors.primary,
                    minimumSize: const Size.fromHeight(48),
                  ),
                  onPressed:
                      _saving ||
                          _picking ||
                          _newPhotoPaths.isEmpty ||
                          _noteController.text.trim().length < 3
                      ? null
                      : _complete,
                  child: _saving
                      ? const SizedBox(
                          width: 21,
                          height: 21,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Tandai Selesai'),
                ),
              ),
            )
          : null,
    );
  }

  Widget _summaryCard() => _card(
    child: Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: _report.thumbnailUrl == null
              ? const _PhotoPlaceholder()
              : Image.network(
                  _report.thumbnailUrl!,
                  width: 64,
                  height: 64,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const _PhotoPlaceholder(),
                ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _report.category.name,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF18365F),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _report.address ?? 'Alamat tidak tersedia',
                style: const TextStyle(fontSize: 11, color: Colors.blueGrey),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _progressCard() => _card(
    title: 'Progress laporan',
    child: Column(
      children: _report.statusHistory.isEmpty
          ? [const Text('Belum ada riwayat status.')]
          : _report.statusHistory
                .map(
                  (entry) => Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 24,
                        child: Column(
                          children: [
                            Icon(
                              Icons.circle,
                              size: 13,
                              color: entry.newStatus == _report.status
                                  ? WargaColors.accent
                                  : WargaColors.primary,
                            ),
                            if (entry != _report.statusHistory.last)
                              Container(
                                height: 26,
                                width: 2,
                                color: const Color(0xFFD8E0EC),
                              ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 9),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                entry.newStatus.label,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF18365F),
                                ),
                              ),
                              Text(
                                entry.note ?? _dateTime(entry.createdAt),
                                style: const TextStyle(fontSize: 10),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Text(
                        _dateTime(entry.createdAt),
                        style: const TextStyle(
                          fontSize: 9,
                          color: Colors.blueGrey,
                        ),
                      ),
                    ],
                  ),
                )
                .toList(),
    ),
  );

  Widget _proofAndNoteCard() => _card(
    title: 'Bukti penanganan',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_isProcessing) ...[
          const Text(
            'Minimal 1, maksimal 3 foto',
            style: TextStyle(fontSize: 10, color: Colors.blueGrey),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _picking ? null : _takePhoto,
            icon: const Icon(Icons.photo_camera_rounded),
            label: const Text('Ambil Foto'),
          ),
          TextButton(
            onPressed: _picking ? null : _pickPhotos,
            child: const Text('Pilih dari galeri'),
          ),
        ],
        const SizedBox(height: 8),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            ..._report.completionPhotos.map(
              (photo) => _networkPhoto(photo.url),
            ),
            ..._newPhotoPaths.asMap().entries.map(
              (entry) => Stack(
                clipBehavior: Clip.none,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SizedBox(
                      width: 100,
                      height: 100,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.file(File(entry.value), fit: BoxFit.cover),
                          const Icon(
                            Icons.image_outlined,
                            color: Color(0xFF526B91),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_isProcessing)
                    Positioned(
                      right: 0,
                      top: 0,
                      child: InkWell(
                        onTap: () => _removePhoto(entry.key),
                        child: Container(
                          width: 28,
                          height: 28,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Color(0xCC303846),
                          ),
                          child: const Icon(
                            Icons.close,
                            size: 16,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (_isProcessing &&
                _report.completionPhotos.length + _newPhotoPaths.length < 3)
              for (
                var index = 0;
                index <
                    3 - _report.completionPhotos.length - _newPhotoPaths.length;
                index++
              )
                SizedBox(
                  width: 100,
                  height: 100,
                  child: InkWell(
                    onTap: _picking ? null : _takePhoto,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        border: Border.all(color: WargaColors.primary),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: _picking
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                ),
                              )
                            : const Icon(
                                Icons.add_rounded,
                                size: 32,
                                color: WargaColors.primary,
                              ),
                      ),
                    ),
                  ),
                ),
            if (_report.completionPhotos.isEmpty && _newPhotoPaths.isEmpty)
              const Text(
                'Belum ada foto bukti.',
                style: TextStyle(fontSize: 11, color: Colors.blueGrey),
              ),
          ],
        ),
        const SizedBox(height: 6),
        Align(
          alignment: Alignment.centerRight,
          child: Text(
            '${_report.completionPhotos.length + _newPhotoPaths.length}/3 foto',
            style: const TextStyle(fontSize: 10, color: Colors.blueGrey),
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'Catatan penanganan',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: Color(0xFF18365F),
          ),
        ),
        const SizedBox(height: 6),
        if (_isProcessing)
          TextField(
            controller: _noteController,
            minLines: 3,
            maxLines: 4,
            maxLength: 2000,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Tuliskan tindakan yang sudah dilakukan...',
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.all(12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFCAD5E5)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFCAD5E5)),
              ),
            ),
          )
        else
          Container(
            width: double.infinity,
            constraints: const BoxConstraints(minHeight: 56),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFFCAD5E5)),
              borderRadius: BorderRadius.circular(12),
              color: Colors.white,
            ),
            child: Text(_report.completionNote ?? 'Belum ada catatan.'),
          ),
      ],
    ),
  );
}

Widget _networkPhoto(String url) => ClipRRect(
  borderRadius: BorderRadius.circular(10),
  child: Image.network(
    url,
    width: 64,
    height: 64,
    fit: BoxFit.cover,
    errorBuilder: (_, _, _) => const _PhotoPlaceholder(),
  ),
);

Widget _card({String? title, required Widget child}) => Container(
  padding: const EdgeInsets.all(14),
  decoration: BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(16),
    boxShadow: const [
      BoxShadow(color: Color(0x10000000), blurRadius: 10, offset: Offset(0, 2)),
    ],
  ),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (title != null) ...[
        Text(
          title,
          style: const TextStyle(
            color: Color(0xFF18365F),
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
      ],
      child,
    ],
  ),
);

class _PhotoPlaceholder extends StatelessWidget {
  const _PhotoPlaceholder();

  @override
  Widget build(BuildContext context) => Container(
    width: 64,
    height: 64,
    color: const Color(0xFFD7E1F1),
    alignment: Alignment.center,
    child: const Icon(Icons.image_outlined, color: Color(0xFF526B91)),
  );
}

String _dateTime(DateTime date) =>
    '${date.day} ${_month(date.month)}, ${date.hour.toString().padLeft(2, '0')}.${date.minute.toString().padLeft(2, '0')}';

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
