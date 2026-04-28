import 'package:geolocator/geolocator.dart' as geolocator;

/// 端末位置情報 SDK へアクセスする data service 契約です。
abstract interface class DeviceLocationService {
  /// 端末の位置情報サービスが有効かどうかを返します。
  Future<bool> isLocationServiceEnabled();

  /// 現在の foreground 位置情報権限を返します。
  Future<geolocator.LocationPermission> checkPermission();

  /// foreground 位置情報権限をリクエストします。
  Future<geolocator.LocationPermission> requestPermission();

  /// 端末の現在位置を 1 回取得します。
  Future<geolocator.Position> getCurrentPosition();
}
