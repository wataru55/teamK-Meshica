import 'package:meshica_mobile_app/domain/model/profile.dart';
import 'package:meshica_mobile_app/domain/repository_interface/profile_repository.dart';

/// 指定ユーザーのプロフィールを取得する use case です。
final class GetUserProfileUseCase {
  const GetUserProfileUseCase(this._repository);

  final ProfileRepository _repository;

  /// [userId] に対応するプロフィールを返します。
  Future<Profile> execute({required String userId}) {
    return _repository.getUserProfile(userId: userId);
  }
}
