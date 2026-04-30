import 'package:meshica_mobile_app/domain/model/login_session.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'auth_session_controller.g.dart';

/// アプリ起動中に復元または確立済みのログインセッションを保持する controller です。
@Riverpod(keepAlive: true)
class AuthSessionController extends _$AuthSessionController {
  @override
  LoginSession? build() {
    return null;
  }

  /// 認証済みセッションを現在のアプリ状態へ反映します。
  void setSession(LoginSession session) {
    state = session;
  }

  /// 認証済みセッションを現在のアプリ状態から削除します。
  void clear() {
    state = null;
  }
}
