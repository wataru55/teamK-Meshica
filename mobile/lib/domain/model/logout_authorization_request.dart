import 'package:freezed_annotation/freezed_annotation.dart';

part 'logout_authorization_request.freezed.dart';

/// Cognito Hosted UI logout をシステムブラウザで開くためのリクエストです。
@freezed
abstract class LogoutAuthorizationRequest with _$LogoutAuthorizationRequest {
  const LogoutAuthorizationRequest._();

  /// [logoutUrl] は Cognito `/logout` endpoint に必要な query を付与済みの URL です。
  const factory LogoutAuthorizationRequest({
    required Uri logoutUrl,
    required String callbackUrlScheme,
  }) = _LogoutAuthorizationRequest;

  /// Cognito base URL、client id、logout callback URI から logout URL を組み立てます。
  factory LogoutAuthorizationRequest.cognitoHostedUi({
    required Uri cognitoBaseUrl,
    required String clientId,
    required Uri logoutUri,
  }) {
    if (!cognitoBaseUrl.hasScheme || cognitoBaseUrl.host.isEmpty) {
      throw const FormatException('COGNITO_URL is invalid.');
    }
    if (clientId.trim().isEmpty) {
      throw const FormatException('client_id is empty.');
    }
    if (!logoutUri.hasScheme || logoutUri.host.isEmpty) {
      throw const FormatException('logout_uri is invalid.');
    }

    return LogoutAuthorizationRequest(
      logoutUrl: cognitoBaseUrl.replace(
        path: '/logout',
        queryParameters: {
          'client_id': clientId,
          'logout_uri': logoutUri.toString(),
        },
      ),
      callbackUrlScheme: logoutUri.scheme,
    );
  }
}
