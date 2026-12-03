import '../../../../core/config/api_config.dart';

/// Menyesuaikan host/port URL media agar selaras dengan [ApiConfig.baseUrl].
String resolveReportMediaUrl(String rawUrl) {
  final trimmed = rawUrl.trim().replaceAll('\\', '/');
  if (trimmed.isEmpty) return trimmed;
  final parsed = Uri.tryParse(trimmed);
  if (parsed == null) return trimmed;
  final base = Uri.tryParse(ApiConfig.baseUrl);
  if (base == null || !base.hasAuthority) return trimmed;

  // Hitung prefix path sebelum '/api' (mis. '/laporfas/public' pada XAMPP/Laragon).
  final basePrefix = _apiPrefix(base.path);

  if (!parsed.hasScheme) {
    final normalizedPath = trimmed.startsWith('/') ? trimmed : '/$trimmed';
    return Uri(
      scheme: base.scheme,
      host: base.host,
      port: base.hasPort ? base.port : null,
      path: _withPrefix(basePrefix, normalizedPath),
    ).toString();
  }

  final host = parsed.host.toLowerCase();
  final isLocalAddress = _isLocalAddress(host);
  final isMediaOriginMismatch =
      isLocalAddress &&
      (host != base.host.toLowerCase() ||
          parsed.scheme != base.scheme ||
          parsed.port != base.port);

  if (isMediaOriginMismatch) {
    return parsed
        .replace(
          scheme: base.scheme,
          host: base.host,
          port: base.hasPort ? base.port : null,
          path: _withPrefix(basePrefix, parsed.path),
        )
        .toString();
  }

  return trimmed;
}

bool _isLocalAddress(String host) {
  if (host == 'localhost' || host == '::1' || host.endsWith('.local')) {
    return true;
  }

  final octets = host.split('.');
  if (octets.length == 4) {
    final address = octets.map(int.tryParse).toList();
    if (address.any((octet) => octet == null || octet < 0 || octet > 255)) {
      return false;
    }

    final first = address[0]!;
    final second = address[1]!;
    return first == 10 ||
        first == 127 ||
        (first == 172 && second >= 16 && second <= 31) ||
        (first == 192 && second == 168) ||
        (first == 169 && second == 254);
  }

  return host.startsWith('fc') ||
      host.startsWith('fd') ||
      host.startsWith('fe80:');
}

String _apiPrefix(String basePath) {
  final trimmed = basePath.endsWith('/') && basePath.length > 1
      ? basePath.substring(0, basePath.length - 1)
      : basePath;
  if (trimmed == '/api') return '';
  if (trimmed.endsWith('/api')) {
    return trimmed.substring(0, trimmed.length - 4);
  }
  return '';
}

String _withPrefix(String prefix, String path) {
  if (prefix.isEmpty || path.startsWith('$prefix/')) return path;
  return '$prefix$path';
}
