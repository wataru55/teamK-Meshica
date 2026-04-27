import 'package:meshica_mobile_app/domain/repository_interface/auth_repository.dart';

/// backend API request 前に有効な Access Token を解決する use case です。
final class EnsureValidAccessTokenUseCase {
  const EnsureValidAccessTokenUseCase(this._repository);

  final AuthRepository _repository;

  /// session が無ければ `null`、必要なら refresh 済みの Access Token を返します。
  Future<String?> execute() {
    return _repository.ensureValidAccessToken();
  }
}
