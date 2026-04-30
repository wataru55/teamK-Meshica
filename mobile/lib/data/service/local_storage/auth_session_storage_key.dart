import 'package:meshica_mobile_app/data/service/local_storage/local_storage_key.dart';

/// 認証 session store が所有する SecureStorage key です。
enum AuthSessionStorageKey with LocalStorageKey {
  sessionUserId,
  sessionAccessToken,
  sessionRefreshToken,
  sessionAccessTokenExpiresAt,
  sessionTokenEndpoint,
  sessionClientId,
  pendingState,
  pendingCodeVerifier,
  pendingAuthorizationEndpoint,
  pendingTokenEndpoint,
  pendingClientId,
  pendingRedirectUri
  ;

  @override
  String get value {
    return switch (this) {
      AuthSessionStorageKey.sessionUserId => 'auth.session.user_id',
      AuthSessionStorageKey.sessionAccessToken => 'auth.session.access_token',
      AuthSessionStorageKey.sessionRefreshToken => 'auth.session.refresh_token',
      AuthSessionStorageKey.sessionAccessTokenExpiresAt =>
        'auth.session.access_token_expires_at',
      AuthSessionStorageKey.sessionTokenEndpoint =>
        'auth.session.token_endpoint',
      AuthSessionStorageKey.sessionClientId => 'auth.session.client_id',
      AuthSessionStorageKey.pendingState => 'auth.pending.state',
      AuthSessionStorageKey.pendingCodeVerifier => 'auth.pending.code_verifier',
      AuthSessionStorageKey.pendingAuthorizationEndpoint =>
        'auth.pending.authorization_endpoint',
      AuthSessionStorageKey.pendingTokenEndpoint =>
        'auth.pending.token_endpoint',
      AuthSessionStorageKey.pendingClientId => 'auth.pending.client_id',
      AuthSessionStorageKey.pendingRedirectUri => 'auth.pending.redirect_uri',
    };
  }
}
