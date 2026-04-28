import 'package:meshica_mobile_app/domain/model/device_location_permission_status.dart';
import 'package:meshica_mobile_app/domain/repository_interface/device_location_repository.dart';

/// 端末位置情報の permission 状態を確認する use case です。
final class CheckDeviceLocationPermissionUseCase {
  const CheckDeviceLocationPermissionUseCase(this._repository);

  final DeviceLocationRepository _repository;

  /// 権限リクエストや現在地取得は行わず、現在の permission 状態だけを返します。
  Future<DeviceLocationPermissionStatus> execute() {
    return _repository.checkDeviceLocationPermission();
  }
}
