import 'package:meshica_mobile_app/domain/model/buddy_info.dart';
import 'package:meshica_mobile_app/domain/model/device_location.dart';
import 'package:meshica_mobile_app/domain/repository_interface/buddy_repository.dart';

/// 招待コードからバディを作成する use case です。
final class CreateBuddyByInviteCodeUseCase {
  const CreateBuddyByInviteCodeUseCase(this._repository);

  final BuddyRepository _repository;

  /// 指定した招待コードと現在地でバディを作成します。
  Future<BuddyInfo> execute({
    required String code,
    required DeviceLocation location,
  }) {
    return _repository.createBuddyByInviteCode(
      code: code,
      location: location,
    );
  }
}
