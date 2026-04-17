//
//  Generated code. Do not modify.
//  source: public/auth/v1/identity.proto
//

import "package:connectrpc/connect.dart" as connect;
import "identity.pb.dart" as publicauthv1identity;
import "identity.connect.spec.dart" as specs;

extension type IdentityServiceClient (connect.Transport _transport) {
  /// メールアドレスから適切な Cognito User Pool を選び、
  /// PKCE challenge を含む Hosted UI の認可 URL を返す。
  Future<publicauthv1identity.StartLoginResponse> startLogin(
    publicauthv1identity.StartLoginRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.IdentityService.startLogin,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  /// モバイルアプリが Cognito から受け取った ID token を backend に渡し、
  /// backend 用の認証済みセッショントークンを受け取る。
  Future<publicauthv1identity.CompleteLoginResponse> completeLogin(
    publicauthv1identity.CompleteLoginRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.IdentityService.completeLogin,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }
}
