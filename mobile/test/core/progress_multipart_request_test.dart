import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mobile/core/network/progress_multipart_request.dart';

void main() {
  test('progress meningkat dan terakhir sama dengan contentLength', () async {
    final file = File('${Directory.systemTemp.path}/laporfas_progress_10kb');
    await file.writeAsBytes(List<int>.filled(10 * 1024, 1));
    final progress = <int>[];
    final request = ProgressMultipartRequest(
      'POST',
      Uri.parse('http://example.test/upload'),
      onProgress: (sent, _) => progress.add(sent),
    );
    request.fields['description'] = 'test';
    request.files.add(await http.MultipartFile.fromPath('photos[]', file.path));

    final total = request.contentLength;
    final stream = request.finalize();
    await for (final _ in stream) {}

    expect(progress, isNotEmpty);
    expect(progress.last, total);
    for (var i = 1; i < progress.length; i++) {
      expect(progress[i], greaterThanOrEqualTo(progress[i - 1]));
    }
    await file.delete();
  });

  test('tanpa progress tetap mengalirkan semua byte', () async {
    final file = File('${Directory.systemTemp.path}/laporfas_progress_plain');
    await file.writeAsBytes(List<int>.filled(1024, 2));
    final request = ProgressMultipartRequest(
      'POST',
      Uri.parse('http://example.test/upload'),
    );
    request.files.add(await http.MultipartFile.fromPath('photos[]', file.path));
    final total = request.contentLength;
    var received = 0;
    final stream = request.finalize();
    await for (final chunk in stream) {
      received += chunk.length;
    }
    expect(received, total);
    await file.delete();
  });
}
