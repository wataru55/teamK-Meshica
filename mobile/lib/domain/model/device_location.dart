import 'package:freezed_annotation/freezed_annotation.dart';

part 'device_location.freezed.dart';

/// 端末から取得した現在地の緯度・経度です。
@freezed
abstract class DeviceLocation with _$DeviceLocation {
  const DeviceLocation._();

  /// [latitude] と [longitude] のみを mobile 内の正規モデルとして保持します。
  const factory DeviceLocation({
    required double latitude,
    required double longitude,
  }) = _DeviceLocation;
}
