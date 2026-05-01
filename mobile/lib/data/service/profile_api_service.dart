import 'package:meshica_mobile_app/data/service/connect/generated/public/community/v1/user.pb.dart';

/// プロフィール関連 API の入出力を扱う service 契約です。
abstract interface class ProfileApiService {
  /// 指定した [request.userId] のプロフィールを取得します。
  Future<GetUserProfileResponse> getUserProfile(GetUserProfileRequest request);

  /// ログイン中ユーザーのプロフィールを更新します。
  Future<UpdateMyProfileResponse> updateMyProfile(
    UpdateMyProfileRequest request,
  );

  /// ログイン中ユーザーの avatar 用 presigned POST 条件を作成します。
  Future<CreateMyAvatarUploadResponse> createMyAvatarUpload(
    CreateMyAvatarUploadRequest request,
  );

  /// S3 upload 済み object key をログイン中ユーザーの avatar として採用します。
  Future<FinalizeMyAvatarUploadResponse> finalizeMyAvatarUpload(
    FinalizeMyAvatarUploadRequest request,
  );
}
