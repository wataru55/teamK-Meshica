import 'package:meshica_mobile_app/domain/model/developer_storage_snapshot.dart';
import 'package:meshica_mobile_app/domain/repository_interface/developer_settings_repository.dart';

/// 開発者画面に表示する storage snapshot を取得する use case です。
final class LoadDeveloperStorageSnapshotUseCase {
  const LoadDeveloperStorageSnapshotUseCase(this._repository);

  final DeveloperSettingsRepository _repository;

  /// 表示可能な local storage / secure storage 状態を返します。
  Future<DeveloperStorageSnapshot> execute() {
    return _repository.loadStorageSnapshot();
  }
}
