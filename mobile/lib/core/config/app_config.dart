abstract final class AppConfig {
  static const _appMode = String.fromEnvironment(
    'APP_MODE',
    defaultValue: 'production',
  );
  static const _apiBaseUrl = String.fromEnvironment('API_BASE_URL');
  static const _missingApiBaseUrlMessage =
      'API_BASE_URL is not set. Run Flutter with '
      '--dart-define-from-file=dart_defines/<dev|staging|production>.json '
      'or set APP_MODE=mock.';
  static const _mockApiBaseUrlAccessMessage =
      'API_BASE_URL is unavailable in mock mode. '
      'Override repositories or services before accessing network transport.';

  static bool get isMock => _appMode == 'mock';

  static String get apiBaseUrl {
    if (_apiBaseUrl.isNotEmpty) {
      return _apiBaseUrl;
    }
    if (isMock) {
      throw StateError(_mockApiBaseUrlAccessMessage);
    }

    validate();
    return _apiBaseUrl;
  }

  static void validate() {
    if (!isMock && _apiBaseUrl.isEmpty) {
      throw StateError(_missingApiBaseUrlMessage);
    }
  }
}
