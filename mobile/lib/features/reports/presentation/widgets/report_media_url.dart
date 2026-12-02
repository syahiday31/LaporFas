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
  final isLocalHost =
      host == 'localhost' || host == '127.0.0.1' || host == '::1';
  final isSameHostMismatch =
      host == base.host.toLowerCase() &&
      (parsed.scheme != base.scheme || (!parsed.hasPort && base.hasPort));

  if ((isLocalHost && (host != base.host.toLowerCase() || parsed.port != base.port || parsed.scheme != base.scheme)) ||
      isSameHostMismatch) {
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
