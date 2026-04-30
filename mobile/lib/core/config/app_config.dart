abstract final class AppConfig {
  static const _appMode = String.fromEnvironment(
    'APP_MODE',
    defaultValue: 'production',
  );
  static const _apiBaseUrl = String.fromEnvironment('API_BASE_URL');
  static const _authRedirectUri = String.fromEnvironment('AUTH_REDIRECT_URI');
  static const _missingApiBaseUrlMessage =
      'API_BASE_URL is not set. Run Flutter with '
      '--dart-define-from-file=dart_defines/<dev|staging|production>.json '
      'or set APP_MODE=mock.';
  static const _missingAuthRedirectUriMessage =
      'AUTH_REDIRECT_URI is not set. Run Flutter with '
      '--dart-define-from-file=dart_defines/<dev|staging|production>.json '
      'or set APP_MODE=mock.';
  static const _mockApiBaseUrlAccessMessage =
      'API_BASE_URL is unavailable in mock mode. '
      'Override repositories or services before accessing network transport.';
  static const _mockAuthRedirectUriAccessMessage =
      'AUTH_REDIRECT_URI is unavailable in mock mode. '
      'Override AuthRepository before starting login.';

  static String get appMode => _appMode;

  static String get apiBaseUrlValue => _apiBaseUrl;

  static String get authRedirectUriValue => _authRedirectUri;

  static bool get isMock => _appMode == 'mock';

  static bool get isProduction => _appMode == 'production';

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

  static String get authRedirectUri {
    if (_authRedirectUri.isNotEmpty) {
      return _authRedirectUri;
    }
    if (isMock) {
      throw StateError(_mockAuthRedirectUriAccessMessage);
    }

    validate();
    return _authRedirectUri;
  }

  static void validate() {
    if (!isMock && _apiBaseUrl.isEmpty) {
      throw StateError(_missingApiBaseUrlMessage);
    }
    if (!isMock && _authRedirectUri.isEmpty) {
      throw StateError(_missingAuthRedirectUriMessage);
    }
  }
}
