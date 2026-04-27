import 'package:meshica_mobile_app/domain/repository_interface/auth_repository.dart';

/// 端末側の認証情報を削除する use case です。
final class LogoutUseCase {
  const LogoutUseCase(this._repository);

  final AuthRepository _repository;

  /// 保存済み session と pending login transaction を削除します。
  Future<void> execute() {
    return _repository.logout();
  }
}
