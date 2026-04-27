import 'package:meshica_mobile_app/domain/model/login_authorization_request.dart';
import 'package:meshica_mobile_app/domain/repository_interface/auth_repository.dart';

/// システムブラウザを開いて Cognito callback URL を受け取る use case です。
final class RequestLoginAuthorizationUseCase {
  const RequestLoginAuthorizationUseCase(this._repository);

  final AuthRepository _repository;

  /// [request] の認可 URL を開き、callback URL を返します。
  Future<Uri> execute(LoginAuthorizationRequest request) {
    return _repository.requestAuthorization(request);
  }
}
