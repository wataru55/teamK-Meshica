import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/data/service/auth_token_service.dart';
import 'package:meshica_mobile_app/data/service/local_storage/auth_session_store.dart';
import 'package:meshica_mobile_app/domain/model/login_session.dart';

/// request 直前に有効な Access Token を解決し、必要なら refresh する service です。
final class AuthAccessTokenResolver {
  AuthAccessTokenResolver(
    this._sessionStore,
    this._tokenService, {
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final AuthSessionStore _sessionStore;
  final AuthTokenService _tokenService;
  final DateTime Function() _now;
  Future<LoginSession>? _refreshInFlight;

  /// 保存済み session があれば有効な Access Token を返します。
  Future<String?> resolveAccessToken() async {
    final session = await _sessionStore.readSession();
    if (session == null) {
      return null;
    }
    if (!session.shouldRefreshAccessTokenAt(_now().toUtc())) {
      return session.accessToken;
    }

    final refreshedSession = await refreshAccessToken(session);
    return refreshedSession.accessToken;
  }

  /// 同時 refresh を 1 回にまとめ、成功した session を保存します。
  Future<LoginSession> refreshAccessToken(LoginSession session) async {
    final inFlight = _refreshInFlight;
    if (inFlight != null) {
      return inFlight;
    }

    final future = _refreshAndPersist(session);
    _refreshInFlight = future;
    try {
      return await future;
    } finally {
      if (identical(_refreshInFlight, future)) {
        _refreshInFlight = null;
      }
    }
  }

  Future<LoginSession> _refreshAndPersist(LoginSession session) async {
    try {
      final refreshedSession = await _tokenService.refreshAccessToken(session);
      await _sessionStore.writeSession(refreshedSession);

      return refreshedSession;
    } on AuthException {
      await _sessionStore.clearSession();
      rethrow;
    }
  }
}
