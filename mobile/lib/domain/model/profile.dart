import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:meshica_mobile_app/domain/model/organization_model.dart';

part 'profile.freezed.dart';

/// プロフィール画面で扱うアプリ内の正規モデルです。
@freezed
abstract class Profile with _$Profile {
  const Profile._();

  /// [userId] はプロフィール対象ユーザー、[isLoginUser] は自分画面かどうかを表します。
  const factory Profile({
    required String userId,
    required String name,
    required OrganizationModel organization,
    required bool isLoginUser,
    String? bio,
    String? avatarPath,
  }) = _Profile;
}

/// `UpdateMyProfileRequest` の field presence を表す入力モデルです。
@freezed
abstract class ProfileUpdateInput with _$ProfileUpdateInput {
  const ProfileUpdateInput._();

  /// `null` は未送信、空文字は空文字更新として扱います。
  const factory ProfileUpdateInput({String? name, String? bio}) =
      _ProfileUpdateInput;

  /// 送信対象の field が 1 つ以上あるかを返します。
  bool get hasChanges => name != null || bio != null;
}
