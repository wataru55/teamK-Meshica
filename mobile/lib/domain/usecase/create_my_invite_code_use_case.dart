import 'package:meshica_mobile_app/domain/model/buddy_invite_code.dart';
import 'package:meshica_mobile_app/domain/model/device_location.dart';
import 'package:meshica_mobile_app/domain/repository_interface/buddy_repository.dart';

/// バディ招待コードを発行する use case です。
final class CreateMyInviteCodeUseCase {
  const CreateMyInviteCodeUseCase(this._repository);

  final BuddyRepository _repository;

  /// 指定した現在地で、ログイン中ユーザーのバディ招待コードを発行します。
  Future<BuddyInviteCode> execute({required DeviceLocation location}) {
    return _repository.createMyInviteCode(location: location);
  }
}
