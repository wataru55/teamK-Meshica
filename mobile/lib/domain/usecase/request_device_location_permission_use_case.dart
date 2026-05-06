import 'package:meshica_mobile_app/domain/model/device_location_permission_status.dart';
import 'package:meshica_mobile_app/domain/repository_interface/device_location_repository.dart';

/// 端末位置情報の foreground permission をリクエストする use case です。
final class RequestDeviceLocationPermissionUseCase {
  const RequestDeviceLocationPermissionUseCase(this._repository);

  final DeviceLocationRepository _repository;

  /// OS の permission dialog を必要に応じて表示し、結果の permission 状態を返します。
  Future<DeviceLocationPermissionStatus> execute() {
    return _repository.requestDeviceLocationPermission();
  }
}
