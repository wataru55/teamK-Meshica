//
//  Generated code. Do not modify.
//  source: public/auth/v1/identity.proto
//

import "package:connectrpc/connect.dart" as connect;
import "identity.pb.dart" as publicauthv1identity;

abstract final class IdentityService {
  /// Fully-qualified name of the IdentityService service.
  static const name = 'public.auth.v1.IdentityService';

  static const startLogin = connect.Spec(
    '/$name/StartLogin',
    connect.StreamType.unary,
    publicauthv1identity.StartLoginRequest.new,
    publicauthv1identity.StartLoginResponse.new,
  );

  static const syncIdentity = connect.Spec(
    '/$name/SyncIdentity',
    connect.StreamType.unary,
    publicauthv1identity.SyncIdentityRequest.new,
    publicauthv1identity.SyncIdentityResponse.new,
  );
}
