import 'package:meshica_mobile_app/data/service/connect/generated/public/auth/v1/identity.pb.dart';

/// 認証 API の入出力を扱う service 契約です。
abstract interface class IdentityApiService {
  /// メールアドレスを渡して Cognito 認可 URL を取得します。
  Future<StartLoginResponse> startLogin(StartLoginRequest request);

  /// Access Token を Authorization header に付けて app user と同期します。
  Future<SyncIdentityResponse> syncIdentity(
    SyncIdentityRequest request, {
    required String accessToken,
  });
}
