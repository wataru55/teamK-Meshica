import 'package:meshica_mobile_app/domain/model/device_location.dart';
import 'package:meshica_mobile_app/domain/repository_interface/device_location_repository.dart';

/// 端末の現在地を 1 回取得する use case です。
final class FetchCurrentDeviceLocationUseCase {
  const FetchCurrentDeviceLocationUseCase(this._repository);

  final DeviceLocationRepository _repository;

  /// 呼び出し元の任意タイミングで現在地を取得します。
  Future<DeviceLocation> execute() {
    return _repository.fetchCurrentDeviceLocation();
  }
}
