import 'package:geolocator/geolocator.dart' as geolocator;
import 'package:meshica_mobile_app/data/service/device_location_service.dart';

/// `geolocator` を使って端末の現在地を取得する service 実装です。
final class GeolocatorDeviceLocationService implements DeviceLocationService {
  const GeolocatorDeviceLocationService({
    geolocator.LocationAccuracy accuracy = geolocator.LocationAccuracy.medium,
    Duration timeLimit = const Duration(seconds: 10),
  }) : _accuracy = accuracy,
       _timeLimit = timeLimit;

  final geolocator.LocationAccuracy _accuracy;
  final Duration _timeLimit;

  @override
  Future<bool> isLocationServiceEnabled() {
    return geolocator.Geolocator.isLocationServiceEnabled();
  }

  @override
  Future<geolocator.LocationPermission> checkPermission() {
    return geolocator.Geolocator.checkPermission();
  }

  @override
  Future<geolocator.LocationPermission> requestPermission() {
    return geolocator.Geolocator.requestPermission();
  }

  @override
  Future<geolocator.Position> getCurrentPosition() {
    return geolocator.Geolocator.getCurrentPosition(
      locationSettings: geolocator.LocationSettings(
        accuracy: _accuracy,
        timeLimit: _timeLimit,
      ),
    );
  }
}
