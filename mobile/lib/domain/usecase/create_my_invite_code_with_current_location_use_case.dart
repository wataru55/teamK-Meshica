import 'package:meshica_mobile_app/domain/model/buddy_invite_code.dart';
import 'package:meshica_mobile_app/domain/repository_interface/buddy_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/device_location_repository.dart';

/// 現在地を取得してからバディ招待コードを発行する use case です。
final class CreateMyInviteCodeWithCurrentLocationUseCase {
  const CreateMyInviteCodeWithCurrentLocationUseCase(
    this._buddyRepository,
    this._deviceLocationRepository,
  );

  final BuddyRepository _buddyRepository;
  final DeviceLocationRepository _deviceLocationRepository;

  /// 実行直前の現在地で、ログイン中ユーザーのバディ招待コードを発行します。
  Future<BuddyInviteCode> execute() async {
    final location = await _deviceLocationRepository
        .fetchCurrentDeviceLocation();

    return _buddyRepository.createMyInviteCode(location: location);
  }
}
