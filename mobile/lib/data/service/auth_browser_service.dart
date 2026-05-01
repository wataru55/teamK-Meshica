import 'package:meshica_mobile_app/domain/model/login_authorization_request.dart';
import 'package:meshica_mobile_app/domain/model/logout_authorization_request.dart';

/// 認可 URL をシステムブラウザで開き、callback URL を受け取る service 契約です。
abstract interface class AuthBrowserService {
  /// [request] を使ってブラウザ認証を行い、callback URL を返します。
  Future<Uri> authenticate(LoginAuthorizationRequest request);

  /// [request] を使って Hosted UI logout を行い、callback URL を返します。
  Future<Uri> logout(LogoutAuthorizationRequest request);
}
