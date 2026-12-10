import 'dart:async';

import 'package:http/http.dart' as http;

typedef ProgressCallback = void Function(int sent, int total);

class ProgressMultipartRequest extends http.MultipartRequest {
  ProgressMultipartRequest(super.method, super.url, {this.onProgress});

  final ProgressCallback? onProgress;

  @override
  http.ByteStream finalize() {
    final stream = super.finalize();
    if (onProgress == null) return stream;

    final total = contentLength;
    var sent = 0;
    final transformer = StreamTransformer<List<int>, List<int>>.fromHandlers(
      handleData: (chunk, sink) {
        sent += chunk.length;
        onProgress!(sent, total);
        sink.add(chunk);
      },
    );
    return http.ByteStream(stream.transform(transformer));
  }
}
