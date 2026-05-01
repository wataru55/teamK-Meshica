import 'package:meshica_mobile_app/data/service/connect/generated/public/community/v1/user.connect.client.dart'
    as user_connect;
import 'package:meshica_mobile_app/data/service/connect/generated/public/community/v1/user.pb.dart';
import 'package:meshica_mobile_app/data/service/profile_api_service.dart';

/// 生成済み `UserServiceClient` を使うプロフィール API service 実装です。
class ConnectProfileApiService implements ProfileApiService {
  const ConnectProfileApiService(this._client);

  final user_connect.UserServiceClient _client;

  @override
  Future<GetUserProfileResponse> getUserProfile(
    GetUserProfileRequest request,
  ) {
    return _client.getUserProfile(request);
  }

  @override
  Future<UpdateMyProfileResponse> updateMyProfile(
    UpdateMyProfileRequest request,
  ) {
    return _client.updateMyProfile(request);
  }

  @override
  Future<CreateMyAvatarUploadResponse> createMyAvatarUpload(
    CreateMyAvatarUploadRequest request,
  ) {
    return _client.createMyAvatarUpload(request);
  }

  @override
  Future<FinalizeMyAvatarUploadResponse> finalizeMyAvatarUpload(
    FinalizeMyAvatarUploadRequest request,
  ) {
    return _client.finalizeMyAvatarUpload(request);
  }
}
