import 'package:meshica_mobile_app/domain/model/profile.dart';

/// プロフィール取得 / 更新の domain 契約です。
abstract interface class ProfileRepository {
  /// 指定した [userId] のプロフィールを返します。
  Future<Profile> getUserProfile({required String userId});

  /// 更新対象の field だけを [input] から組み立てて送信します。
  Future<Profile> updateMyProfile(ProfileUpdateInput input);
}
