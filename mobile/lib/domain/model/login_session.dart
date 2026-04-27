import 'package:freezed_annotation/freezed_annotation.dart';

part 'login_session.freezed.dart';

/// backend API に使う bearer token と refresh に必要な metadata を保持するログインセッションです。
@freezed
abstract class LoginSession with _$LoginSession {
  const LoginSession._();

  /// [accessToken] と [refreshToken] は secure storage に保存する機密値です。
  const factory LoginSession({
    required String userId,
    required String accessToken,
    required String refreshToken,
    required DateTime accessTokenExpiresAt,
    required Uri tokenEndpoint,
    required String clientId,
  }) = _LoginSession;

  /// 指定時刻で Access Token がまだ有効かを返します。
  bool isAccessTokenValidAt(DateTime now) {
    return accessTokenExpiresAt.toUtc().isAfter(now.toUtc());
  }

  /// 期限切れ、または期限前 refresh の猶予内なら true を返します。
  bool shouldRefreshAccessTokenAt(
    DateTime now, {
    Duration refreshMargin = const Duration(minutes: 5),
  }) {
    return !accessTokenExpiresAt.toUtc().isAfter(
      now.toUtc().add(refreshMargin),
    );
  }
}
