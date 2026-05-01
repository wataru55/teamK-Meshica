import 'package:meshica_mobile_app/domain/model/buddy_info.dart';
import 'package:meshica_mobile_app/domain/repository_interface/buddy_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/device_location_repository.dart';

/// 現在地を取得してから招待コードでバディを作成する use case です。
final class CreateBuddyByInviteCodeWithCurrentLocationUseCase {
  const CreateBuddyByInviteCodeWithCurrentLocationUseCase(
    this._buddyRepository,
    this._deviceLocationRepository,
  );

  final BuddyRepository _buddyRepository;
  final DeviceLocationRepository _deviceLocationRepository;

  /// 指定した招待コードと実行直前の現在地でバディを作成します。
  Future<BuddyInfo> execute({required String code}) async {
    final location = await _deviceLocationRepository
        .fetchCurrentDeviceLocation();

    return _buddyRepository.createBuddyByInviteCode(
      code: code,
      location: location,
    );
  }
}
