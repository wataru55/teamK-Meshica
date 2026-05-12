import 'package:meshica_mobile_app/domain/model/device_location.dart';
import 'package:meshica_mobile_app/domain/model/device_location_permission_status.dart';

/// 端末の現在地を取得する domain 契約です。
abstract interface class DeviceLocationRepository {
  /// 端末位置情報の現在の permission 状態を返します。
  Future<DeviceLocationPermissionStatus> checkDeviceLocationPermission();

  /// foreground 位置情報権限をリクエストし、結果の permission 状態を返します。
  Future<DeviceLocationPermissionStatus> requestDeviceLocationPermission();

  /// 端末の現在地を 1 回取得し、緯度・経度を返します。
  Future<DeviceLocation> fetchCurrentDeviceLocation();
}
