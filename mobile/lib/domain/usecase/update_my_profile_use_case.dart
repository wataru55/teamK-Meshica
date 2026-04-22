import 'package:meshica_mobile_app/domain/model/profile.dart';
import 'package:meshica_mobile_app/domain/repository_interface/profile_repository.dart';

/// ログイン中ユーザーのプロフィールを更新する use case です。
final class UpdateMyProfileUseCase {
  const UpdateMyProfileUseCase(this._repository);

  final ProfileRepository _repository;

  /// 更新対象の field を [input] から組み立ててプロフィールを更新します。
  Future<Profile> execute(ProfileUpdateInput input) {
    return _repository.updateMyProfile(input);
  }
}
