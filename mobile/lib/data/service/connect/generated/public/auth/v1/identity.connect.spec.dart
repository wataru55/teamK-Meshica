//
//  Generated code. Do not modify.
//  source: public/auth/v1/identity.proto
//

import "package:connectrpc/connect.dart" as connect;
import "identity.pb.dart" as publicauthv1identity;

abstract final class IdentityService {
  /// Fully-qualified name of the IdentityService service.
  static const name = 'public.auth.v1.IdentityService';

  /// メールアドレスから適切な Cognito User Pool を選び、
  /// PKCE challenge を含む Hosted UI の認可 URL を返す。
  static const startLogin = connect.Spec(
    '/$name/StartLogin',
    connect.StreamType.unary,
    publicauthv1identity.StartLoginRequest.new,
    publicauthv1identity.StartLoginResponse.new,
  );

  /// モバイルアプリが Cognito から受け取った ID token を backend に渡し、
  /// backend 用の認証済みセッショントークンを受け取る。
  static const completeLogin = connect.Spec(
    '/$name/CompleteLogin',
    connect.StreamType.unary,
    publicauthv1identity.CompleteLoginRequest.new,
    publicauthv1identity.CompleteLoginResponse.new,
  );
}
