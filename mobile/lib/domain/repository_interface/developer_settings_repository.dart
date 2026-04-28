import 'package:meshica_mobile_app/domain/model/developer_storage_snapshot.dart';

/// 開発者画面の local storage 表示と dummy toggle 保存を扱う契約です。
abstract interface class DeveloperSettingsRepository {
  /// 開発者画面で表示可能な storage snapshot を返します。
  Future<DeveloperStorageSnapshot> loadStorageSnapshot();

  /// 保存導線検証用の dummy toggle を更新し、更新後の snapshot を返します。
  Future<DeveloperStorageSnapshot> setDummyToggleEnabled({
    required bool isEnabled,
  });
}
