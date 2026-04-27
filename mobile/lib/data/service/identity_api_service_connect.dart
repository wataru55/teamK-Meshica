import 'package:connectrpc/connect.dart' as connect;
import 'package:meshica_mobile_app/data/service/connect/generated/public/auth/v1/identity.connect.client.dart'
    as identity_connect;
import 'package:meshica_mobile_app/data/service/connect/generated/public/auth/v1/identity.pb.dart';
import 'package:meshica_mobile_app/data/service/identity_api_service.dart';

/// 生成済み `IdentityServiceClient` を使う認証 API service 実装です。
final class ConnectIdentityApiService implements IdentityApiService {
  const ConnectIdentityApiService(this._client);

  final identity_connect.IdentityServiceClient _client;

  @override
  Future<StartLoginResponse> startLogin(StartLoginRequest request) {
    return _client.startLogin(request);
  }

  @override
  Future<SyncIdentityResponse> syncIdentity(
    SyncIdentityRequest request, {
    required String accessToken,
  }) {
    final headers = connect.Headers()
      ..set('authorization', ['Bearer $accessToken']);

    return _client.syncIdentity(request, headers: headers);
  }
}
