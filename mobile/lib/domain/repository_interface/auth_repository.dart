import 'package:meshica_mobile_app/domain/model/auth_identity.dart';
import 'package:meshica_mobile_app/domain/model/login_authorization_request.dart';
import 'package:meshica_mobile_app/domain/model/login_session.dart';
import 'package:meshica_mobile_app/domain/model/logout_authorization_request.dart';

/// ログイン開始、callback 完了、session 復元を扱う domain 契約です。
abstract interface class AuthRepository {
  /// メールアドレスを使ってログイン開始用の認可 URL を取得します。
  Future<LoginAuthorizationRequest> startLogin({required String email});

  /// システムブラウザを開き、Cognito callback URL を受け取ります。
  Future<Uri> requestAuthorization(LoginAuthorizationRequest request);

  /// システムブラウザを開き、Cognito logout callback URL を受け取ります。
  Future<Uri> requestLogout(LogoutAuthorizationRequest request);

  /// Cognito callback URL を検証し、token 交換と identity 同期を完了します。
  Future<LoginResult> completeAuthorizationCallback(Uri callbackUrl);

  /// 端末に保存済みのログインセッションを返します。
  Future<LoginSession?> restoreSession();

  /// 必要なら refresh して、backend API に付ける Access Token を返します。
  Future<String?> ensureValidAccessToken();

  /// 指定セッションを Refresh Token grant で更新します。
  Future<LoginSession> refreshAccessToken(LoginSession session);

  /// 保存済み session と pending login transaction を削除します。
  Future<void> logout();
}
