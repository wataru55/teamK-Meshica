import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:meshica_mobile_app/domain/model/login_session.dart';

part 'auth_identity.freezed.dart';

/// 認証後に backend と同期済みのユーザー識別情報です。
@freezed
abstract class AuthIdentity with _$AuthIdentity {
  const AuthIdentity._();

  /// [userId] は backend の `Identity.user_id` と同一の識別子です。
  const factory AuthIdentity({required String userId}) = _AuthIdentity;
}

/// ログイン完了後に UI の遷移判断へ渡す結果です。
@freezed
abstract class LoginResult with _$LoginResult {
  const LoginResult._();

  /// [isNewUser] は永続セッションではなく、ログイン完了直後の導線分岐にだけ使います。
  const factory LoginResult({
    required LoginSession session,
    required AuthIdentity identity,
    required bool isNewUser,
  }) = _LoginResult;
}
