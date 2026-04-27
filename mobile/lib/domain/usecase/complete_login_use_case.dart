import 'package:meshica_mobile_app/domain/model/auth_identity.dart';
import 'package:meshica_mobile_app/domain/repository_interface/auth_repository.dart';

/// Cognito callback URL からログイン完了処理を行う use case です。
final class CompleteLoginUseCase {
  const CompleteLoginUseCase(this._repository);

  final AuthRepository _repository;

  /// [callbackUrl] を検証し、token 交換と identity 同期を完了します。
  Future<LoginResult> execute(Uri callbackUrl) {
    return _repository.completeAuthorizationCallback(callbackUrl);
  }
}
