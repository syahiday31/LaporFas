import '../../../../core/config/api_config.dart';

/// Menyesuaikan host/port URL media lokal agar selaras dengan [ApiConfig.baseUrl].
String resolveReportMediaUrl(String rawUrl) {
  final trimmed = rawUrl.trim();
  final parsed = Uri.tryParse(trimmed);
  if (parsed == null) return trimmed;
  final base = Uri.tryParse(ApiConfig.baseUrl);
  if (base == null || !base.hasAuthority) return trimmed;

  if (!parsed.hasScheme) {
    final normalizedPath = trimmed.startsWith('/') ? trimmed : '/$trimmed';
    return Uri(
      scheme: base.scheme,
      host: base.host,
      port: base.hasPort ? base.port : null,
      path: normalizedPath,
    ).toString();
  }

  final isLocalHost = parsed.host == 'localhost' || parsed.host == '127.0.0.1';
  if (isLocalHost && (parsed.host != base.host || parsed.port != base.port)) {
    return parsed
        .replace(
          scheme: base.scheme,
          host: base.host,
          port: base.hasPort ? base.port : null,
        )
        .toString();
  }

  return trimmed;
}
