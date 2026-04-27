import 'package:meshica_mobile_app/domain/model/login_authorization_request.dart';
import 'package:meshica_mobile_app/domain/repository_interface/auth_repository.dart';

/// メールアドレスからログイン開始用の認可 URL を準備する use case です。
final class StartLoginUseCase {
  const StartLoginUseCase(this._repository);

  final AuthRepository _repository;

  /// [email] を使って Cognito Hosted UI へ進むための URL を返します。
  Future<LoginAuthorizationRequest> execute({required String email}) {
    return _repository.startLogin(email: email);
  }
}
