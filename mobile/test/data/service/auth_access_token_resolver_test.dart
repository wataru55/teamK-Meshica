import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/data/service/auth_access_token_resolver.dart';
import 'package:meshica_mobile_app/data/service/auth_token_service.dart';
import 'package:meshica_mobile_app/data/service/local_storage/auth_session_store.dart';
import 'package:meshica_mobile_app/domain/model/login_session.dart';
import 'package:meshica_mobile_app/domain/model/pending_login_transaction.dart';

void main() {
  group('正常系', () {
    test('期限前refresh猶予外なら保存済みAccess Tokenを返す', () async {
      final now = DateTime.utc(2026, 4, 27, 12);
      final session = _createSession(
        accessToken: 'current-token',
        accessTokenExpiresAt: now.add(const Duration(minutes: 6)),
      );
      final store = _InMemoryAuthSessionStore(session: session);
      final tokenService = _FakeAuthTokenService();
      final resolver = AuthAccessTokenResolver(
        store,
        tokenService,
        now: () => now,
      );

      final accessToken = await resolver.resolveAccessToken();

      expect(accessToken, 'current-token');
      expect(tokenService.refreshCallCount, 0);
    });

    test('期限前refresh猶予内ならrefreshして保存する', () async {
      final now = DateTime.utc(2026, 4, 27, 12);
      final session = _createSession(
        accessToken: 'old-token',
        accessTokenExpiresAt: now.add(const Duration(minutes: 5)),
      );
      final store = _InMemoryAuthSessionStore(session: session);
      final tokenService = _FakeAuthTokenService(
        refreshHandler: (session) async => session.copyWith(
          accessToken: 'new-token',
          accessTokenExpiresAt: now.add(const Duration(hours: 1)),
        ),
      );
      final resolver = AuthAccessTokenResolver(
        store,
        tokenService,
        now: () => now,
      );

      final accessToken = await resolver.resolveAccessToken();

      expect(accessToken, 'new-token');
      expect(store.session?.accessToken, 'new-token');
      expect(tokenService.refreshCallCount, 1);
    });

    test('同時refresh要求を1回にまとめる', () async {
      final now = DateTime.utc(2026, 4, 27, 12);
      final session = _createSession(
        accessToken: 'old-token',
        accessTokenExpiresAt: now.add(const Duration(minutes: 1)),
      );
      final store = _InMemoryAuthSessionStore(session: session);
      final tokenService = _FakeAuthTokenService(
        refreshHandler: (session) async {
          await Future<void>.delayed(Duration.zero);
          return session.copyWith(
            accessToken: 'coalesced-token',
            accessTokenExpiresAt: now.add(const Duration(hours: 1)),
          );
        },
      );
      final resolver = AuthAccessTokenResolver(
        store,
        tokenService,
        now: () => now,
      );

      final results = await Future.wait([
        resolver.resolveAccessToken(),
        resolver.resolveAccessToken(),
      ]);

      expect(results, ['coalesced-token', 'coalesced-token']);
      expect(tokenService.refreshCallCount, 1);
    });
  });
}

LoginSession _createSession({
  required String accessToken,
  required DateTime accessTokenExpiresAt,
}) {
  return LoginSession(
    userId: 'user-1',
    accessToken: accessToken,
    refreshToken: 'refresh-token',
    accessTokenExpiresAt: accessTokenExpiresAt,
    tokenEndpoint: Uri.parse('https://auth.example.com/oauth2/token'),
    clientId: 'client-1',
  );
}

final class _InMemoryAuthSessionStore implements AuthSessionStore {
  _InMemoryAuthSessionStore({this.session});

  LoginSession? session;
  PendingLoginTransaction? pendingTransaction;

  @override
  Future<void> clearPendingTransaction() async {
    pendingTransaction = null;
  }

  @override
  Future<void> clearSession() async {
    session = null;
  }

  @override
  Future<PendingLoginTransaction?> readPendingTransaction() async {
    return pendingTransaction;
  }

  @override
  Future<LoginSession?> readSession() async {
    return session;
  }

  @override
  Future<void> writePendingTransaction(
    PendingLoginTransaction transaction,
  ) async {
    pendingTransaction = transaction;
  }

  @override
  Future<void> writeSession(LoginSession session) async {
    this.session = session;
  }
}

final class _FakeAuthTokenService implements AuthTokenService {
  _FakeAuthTokenService({this.refreshHandler});

  final Future<LoginSession> Function(LoginSession session)? refreshHandler;
  int refreshCallCount = 0;

  @override
  Uri buildAuthorizationUrl({
    required Uri authorizationUrl,
    required PendingLoginTransaction transaction,
  }) {
    throw UnimplementedError();
  }

  @override
  PendingLoginTransaction createPendingTransaction({
    required Uri authorizationUrl,
    required Uri redirectUri,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<AuthTokenSet> exchangeAuthorizationCode({
    required PendingLoginTransaction transaction,
    required Uri callbackUrl,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<LoginSession> refreshAccessToken(LoginSession session) {
    refreshCallCount++;
    final handler = refreshHandler;
    if (handler == null) {
      throw UnimplementedError('refreshHandler is not set');
    }

    return handler(session);
  }
}
