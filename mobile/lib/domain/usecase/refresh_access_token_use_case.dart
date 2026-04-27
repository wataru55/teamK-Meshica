import 'package:meshica_mobile_app/domain/model/login_session.dart';
import 'package:meshica_mobile_app/domain/repository_interface/auth_repository.dart';

/// Refresh Token grant でログインセッションを更新する use case です。
final class RefreshAccessTokenUseCase {
  const RefreshAccessTokenUseCase(this._repository);

  final AuthRepository _repository;

  /// [session] を使って新しい Access Token を取得します。
  Future<LoginSession> execute(LoginSession session) {
    return _repository.refreshAccessToken(session);
  }
}
