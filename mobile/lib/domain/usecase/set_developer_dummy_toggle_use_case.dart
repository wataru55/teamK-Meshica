import 'package:meshica_mobile_app/domain/model/developer_storage_snapshot.dart';
import 'package:meshica_mobile_app/domain/repository_interface/developer_settings_repository.dart';

/// 開発者画面の dummy toggle を保存する use case です。
final class SetDeveloperDummyToggleUseCase {
  const SetDeveloperDummyToggleUseCase(this._repository);

  final DeveloperSettingsRepository _repository;

  /// 保存導線検証用の dummy toggle を更新します。
  Future<DeveloperStorageSnapshot> execute({required bool isEnabled}) {
    return _repository.setDummyToggleEnabled(isEnabled: isEnabled);
  }
}
