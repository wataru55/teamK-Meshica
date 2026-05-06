abstract final class AppConfig {
  static const _appMode = String.fromEnvironment(
    'APP_MODE',
    defaultValue: 'production',
  );
  static const _apiBaseUrl = String.fromEnvironment('API_BASE_URL');
  static const _authRedirectUri = String.fromEnvironment('AUTH_REDIRECT_URI');
  static const _authLogoutRedirectUri = String.fromEnvironment(
    'AUTH_LOGOUT_REDIRECT_URI',
  );
  static const _cognitoUrl = String.fromEnvironment('COGNITO_URL');
  static const _missingApiBaseUrlMessage =
      'API_BASE_URL is not set. Run Flutter with '
      '--dart-define-from-file=dart_defines/<dev|staging|production>.json '
      'or set APP_MODE=mock.';
  static const _missingAuthRedirectUriMessage =
      'AUTH_REDIRECT_URI is not set. Run Flutter with '
      '--dart-define-from-file=dart_defines/<dev|staging|production>.json '
      'or set APP_MODE=mock.';
  static const _missingAuthLogoutRedirectUriMessage =
      'AUTH_LOGOUT_REDIRECT_URI is not set. Run Flutter with '
      '--dart-define-from-file=dart_defines/<dev|staging|production>.json '
      'or set APP_MODE=mock.';
  static const _missingCognitoUrlMessage =
      'COGNITO_URL is not set. Run Flutter with '
      '--dart-define-from-file=dart_defines/<staging|production>.json '
      'or set APP_MODE=dev|mock.';
  static const _mockApiBaseUrlAccessMessage =
      'API_BASE_URL is unavailable in mock mode. '
      'Override repositories or services before accessing network transport.';
  static const _mockAuthRedirectUriAccessMessage =
      'AUTH_REDIRECT_URI is unavailable in mock mode. '
      'Override AuthRepository before starting login.';
  static const _mockAuthLogoutRedirectUriAccessMessage =
      'AUTH_LOGOUT_REDIRECT_URI is unavailable in mock mode. '
      'Override AuthRepository before starting logout.';

  static String get appMode => _appMode;

  static String get apiBaseUrlValue => _apiBaseUrl;

  static String get authRedirectUriValue => _authRedirectUri;

  static String get authLogoutRedirectUriValue => _authLogoutRedirectUri;

  static String get cognitoUrlValue => _cognitoUrl;

  static bool get isMock => _appMode == 'mock';

  static bool get isDev => _appMode == 'dev';

  static bool get isStaging => _appMode == 'staging';

  static bool get isProduction => _appMode == 'production';

  // Temporarily keep the developer screen unavailable on staging.
  // Remove `&& !isStaging` when staging access should be restored.
  static bool get canShowDeveloperScreen => !isProduction && !isStaging;

  static bool get requiresCognitoUrl => isProduction || isStaging;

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

  static String get authLogoutRedirectUri {
    if (_authLogoutRedirectUri.isNotEmpty) {
      return _authLogoutRedirectUri;
    }
    if (isMock) {
      throw StateError(_mockAuthLogoutRedirectUriAccessMessage);
    }

    validate();
    return _authLogoutRedirectUri;
  }

  static String get cognitoUrl => _cognitoUrl;

  static void validate() {
    if (!isMock && _apiBaseUrl.isEmpty) {
      throw StateError(_missingApiBaseUrlMessage);
    }
    if (!isMock && _authRedirectUri.isEmpty) {
      throw StateError(_missingAuthRedirectUriMessage);
    }
    if (!isMock && _authLogoutRedirectUri.isEmpty) {
      throw StateError(_missingAuthLogoutRedirectUriMessage);
    }
    if (!isMock && !isDev && requiresCognitoUrl && _cognitoUrl.isEmpty) {
      throw StateError(_missingCognitoUrlMessage);
    }
  }
}
