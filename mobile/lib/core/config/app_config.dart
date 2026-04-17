abstract final class AppConfig {
  static const _apiBaseUrl = String.fromEnvironment('API_BASE_URL');
  static const _missingApiBaseUrlMessage =
      'API_BASE_URL is not set. Run Flutter with '
      '--dart-define-from-file=dart_defines/<dev|staging|production>.json.';

  static String get apiBaseUrl {
    validate();
    return _apiBaseUrl;
  }

  static void validate() {
    if (_apiBaseUrl.isEmpty) {
      throw StateError(_missingApiBaseUrlMessage);
    }
  }
}
