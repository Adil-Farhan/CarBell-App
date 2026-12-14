/// Compile-time application configuration.
///
/// Override values with `--dart-define` so environment-specific addresses and
/// secrets never need to be edited into source files.
abstract final class AppConfig {
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:5192',
  );

  static Uri apiUri(String path) {
    final base = Uri.parse(apiBaseUrl);
    if (!base.hasScheme || base.host.isEmpty) {
      throw const FormatException('API_BASE_URL must be an absolute URL.');
    }

    final normalizedBase = apiBaseUrl.endsWith('/')
        ? apiBaseUrl.substring(0, apiBaseUrl.length - 1)
        : apiBaseUrl;
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    return Uri.parse('$normalizedBase$normalizedPath');
  }
}
