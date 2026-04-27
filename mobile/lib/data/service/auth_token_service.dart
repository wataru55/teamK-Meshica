import 'package:meshica_mobile_app/domain/model/login_session.dart';
import 'package:meshica_mobile_app/domain/model/pending_login_transaction.dart';

/// Cognito token endpoint と PKCE / state を扱う service 契約です。
abstract interface class AuthTokenService {
  /// 認可 URL から token exchange に必要な pending transaction を作ります。
  PendingLoginTransaction createPendingTransaction({
    required Uri authorizationUrl,
    required Uri redirectUri,
  });

  /// server 返却 URL に mobile 管理の PKCE / state query を付与します。
  Uri buildAuthorizationUrl({
    required Uri authorizationUrl,
    required PendingLoginTransaction transaction,
  });

  /// callback URL を検証し、authorization code grant で token を取得します。
  Future<AuthTokenSet> exchangeAuthorizationCode({
    required PendingLoginTransaction transaction,
    required Uri callbackUrl,
  });

  /// Refresh Token grant で Access Token を更新します。
  Future<LoginSession> refreshAccessToken(LoginSession session);
}

/// Cognito token response 由来の値を Repository へ渡す中間モデルです。
final class AuthTokenSet {
  const AuthTokenSet({
    required this.accessToken,
    required this.refreshToken,
    required this.accessTokenExpiresAt,
  });

  final String accessToken;
  final String refreshToken;
  final DateTime accessTokenExpiresAt;
}
