import 'package:meshica_mobile_app/domain/model/logout_authorization_request.dart';
import 'package:meshica_mobile_app/domain/repository_interface/auth_repository.dart';

/// Cognito Hosted UI logout をシステムブラウザで実行する use case です。
final class RequestLogoutAuthorizationUseCase {
  const RequestLogoutAuthorizationUseCase(this._repository);

  final AuthRepository _repository;

  /// logout endpoint を開き、logout callback URL を返します。
  Future<Uri> execute(LogoutAuthorizationRequest request) {
    return _repository.requestLogout(request);
  }
}
