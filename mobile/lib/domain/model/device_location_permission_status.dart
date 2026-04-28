/// 端末位置情報の permission 状態です。
enum DeviceLocationPermissionStatus {
  /// 位置情報権限が拒否されています。
  denied,

  /// 位置情報権限が恒久的に拒否されています。
  deniedForever,

  /// アプリ使用中のみ位置情報権限が許可されています。
  whileInUse,

  /// 常時位置情報権限が許可されています。
  always,

  /// 位置情報権限の状態を判定できません。
  unableToDetermine,
}

/// 現在地取得へ進める permission 状態かを返します。
extension DeviceLocationPermissionStatusEx on DeviceLocationPermissionStatus {
  /// foreground の one-shot 現在地取得へ進める場合は `true` です。
  bool get canFetchCurrentLocation {
    return this == DeviceLocationPermissionStatus.whileInUse ||
        this == DeviceLocationPermissionStatus.always;
  }
}
