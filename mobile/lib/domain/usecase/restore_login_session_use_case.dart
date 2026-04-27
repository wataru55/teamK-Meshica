import 'package:meshica_mobile_app/domain/model/login_session.dart';
import 'package:meshica_mobile_app/domain/repository_interface/auth_repository.dart';

/// 保存済みログインセッションを復元する use case です。
final class RestoreLoginSessionUseCase {
  const RestoreLoginSessionUseCase(this._repository);

  final AuthRepository _repository;

  /// 保存済み session があれば返し、未ログインなら `null` を返します。
  Future<LoginSession?> execute() {
    return _repository.restoreSession();
  }
}
