import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/data/repository_impl/auth_repository_impl.dart';
import 'package:meshica_mobile_app/data/service/auth_access_token_resolver.dart';
import 'package:meshica_mobile_app/data/service/auth_browser_service.dart';
import 'package:meshica_mobile_app/data/service/auth_token_service.dart';
import 'package:meshica_mobile_app/data/service/connect/generated/public/auth/v1/identity.pb.dart';
import 'package:meshica_mobile_app/data/service/identity_api_service.dart';
import 'package:meshica_mobile_app/data/service/local_storage/auth_session_store.dart';
import 'package:meshica_mobile_app/data/service/local_storage/secure_storage_install_guard.dart';
import 'package:meshica_mobile_app/domain/model/login_authorization_request.dart';
import 'package:meshica_mobile_app/domain/model/login_session.dart';
import 'package:meshica_mobile_app/domain/model/logout_authorization_request.dart';
import 'package:meshica_mobile_app/domain/model/pending_login_transaction.dart';

void main() {
  group('正常系', () {
    test('startLoginはemailのみを送りpending transactionを保存する', () async {
      final identityApiService = _FakeIdentityApiService(
        startLoginHandler: (request) async {
          return StartLoginResponse(
            authorizationUrl:
                'https://auth.example.com/oauth2/authorize?client_id=client-1&response_type=code&identity_provider=ca',
          );
        },
      );
      final tokenService = _FakeAuthTokenService(
        createPendingTransactionHandler:
            ({
              required authorizationUrl,
              required redirectUri,
            }) {
              return _createPendingTransaction(
                authorizationEndpoint: authorizationUrl,
                redirectUri: redirectUri,
              );
            },
        buildAuthorizationUrlHandler:
            ({
              required authorizationUrl,
              required transaction,
            }) {
              return authorizationUrl.replace(
                queryParameters: {
                  ...authorizationUrl.queryParameters,
                  'state': transaction.state,
                  'redirect_uri': transaction.redirectUri.toString(),
                  'code_challenge': 'challenge',
                  'code_challenge_method': 'S256',
                },
              );
            },
      );
      final store = _InMemoryAuthSessionStore();
      final repository = _createRepository(
        identityApiService: identityApiService,
        tokenService: tokenService,
        store: store,
      );

      final request = await repository.startLogin(email: 'taro@example.com');

      expect(
        identityApiService.lastStartLoginRequest?.email,
        'taro@example.com',
      );
      expect(request.callbackUrlScheme, 'meshica-dev');
      expect(
        request.authorizationUrl.queryParameters['code_challenge'],
        'challenge',
      );
      expect(store.pendingTransaction?.state, 'state-1');
    });

    test(
      'completeAuthorizationCallbackはtoken交換とidentity同期後にsessionを保存する',
      () async {
        final now = DateTime.utc(2026, 4, 27, 12);
        final pendingTransaction = _createPendingTransaction(
          authorizationEndpoint: Uri.parse(
            'https://auth.example.com/oauth2/authorize?client_id=client-1',
          ),
          redirectUri: Uri.parse('meshica-dev://auth/callback'),
        );
        final store = _InMemoryAuthSessionStore(
          pendingTransaction: pendingTransaction,
        );
        final identityApiService = _FakeIdentityApiService(
          syncIdentityHandler: (request, accessToken) async {
            expect(accessToken, 'access-token');

            return SyncIdentityResponse(
              identity: Identity(userId: 'user-1'),
              isNewUser: true,
            );
          },
        );
        final tokenService = _FakeAuthTokenService(
          exchangeAuthorizationCodeHandler:
              ({
                required transaction,
                required callbackUrl,
              }) async {
                expect(transaction, pendingTransaction);
                expect(callbackUrl.queryParameters['code'], 'code-1');

                return AuthTokenSet(
                  accessToken: 'access-token',
                  refreshToken: 'refresh-token',
                  accessTokenExpiresAt: now.add(const Duration(hours: 1)),
                );
              },
        );
        final repository = _createRepository(
          identityApiService: identityApiService,
          tokenService: tokenService,
          store: store,
        );

        final result = await repository.completeAuthorizationCallback(
          Uri.parse('meshica-dev://auth/callback?code=code-1&state=state-1'),
        );

        expect(result.identity.userId, 'user-1');
        expect(result.isNewUser, isTrue);
        expect(result.session.accessToken, 'access-token');
        expect(store.session?.refreshToken, 'refresh-token');
        expect(store.pendingTransaction, isNull);
      },
    );

    test('logoutはsecure storage全体を現在installとして削除する', () async {
      final secureStorageResetter = _FakeSecureStorageResetter();
      final repository = _createRepository(
        secureStorageResetter: secureStorageResetter,
      );

      await repository.logout();

      expect(secureStorageResetter.clearCount, 1);
    });
  });

  group('異常系', () {
    test('completeAuthorizationCallback失敗時はpending transactionを削除する', () async {
      final store = _InMemoryAuthSessionStore(
        pendingTransaction: _createPendingTransaction(
          authorizationEndpoint: Uri.parse(
            'https://auth.example.com/oauth2/authorize?client_id=client-1',
          ),
          redirectUri: Uri.parse('meshica-dev://auth/callback'),
        ),
      );
      final repository = _createRepository(
        tokenService: _FakeAuthTokenService(
          exchangeAuthorizationCodeHandler:
              ({
                required transaction,
                required callbackUrl,
              }) async {
                throw const AuthException(message: 'invalid state');
              },
        ),
        store: store,
      );

      await expectLater(
        repository.completeAuthorizationCallback(
          Uri.parse('meshica-dev://auth/callback?code=code-1&state=bad'),
        ),
        throwsA(isA<AuthException>()),
      );
      expect(store.pendingTransaction, isNull);
    });
  });
}

AuthRepositoryImpl _createRepository({
  _FakeIdentityApiService? identityApiService,
  _FakeAuthTokenService? tokenService,
  _InMemoryAuthSessionStore? store,
  _FakeSecureStorageResetter? secureStorageResetter,
}) {
  final resolvedStore = store ?? _InMemoryAuthSessionStore();
  final resolvedTokenService = tokenService ?? _FakeAuthTokenService();

  return AuthRepositoryImpl(
    identityApiService: identityApiService ?? _FakeIdentityApiService(),
    tokenService: resolvedTokenService,
    browserService: const _FakeAuthBrowserService(),
    sessionStore: resolvedStore,
    secureStorageResetter:
        secureStorageResetter ?? _FakeSecureStorageResetter(),
    accessTokenResolver: AuthAccessTokenResolver(
      resolvedStore,
      resolvedTokenService,
      now: () => DateTime.utc(2026, 4, 27, 12),
    ),
    redirectUri: Uri.parse('meshica-dev://auth/callback'),
  );
}

PendingLoginTransaction _createPendingTransaction({
  required Uri authorizationEndpoint,
  required Uri redirectUri,
}) {
  return PendingLoginTransaction(
    state: 'state-1',
    codeVerifier: 'code-verifier',
    authorizationEndpoint: authorizationEndpoint,
    tokenEndpoint: Uri.parse('https://auth.example.com/oauth2/token'),
    clientId: 'client-1',
    redirectUri: redirectUri,
  );
}

final class _FakeSecureStorageResetter implements SecureStorageResetter {
  var clearCount = 0;

  @override
  Future<void> clearSecureStorageForCurrentInstall() async {
    clearCount++;
  }
}

final class _InMemoryAuthSessionStore implements AuthSessionStore {
  _InMemoryAuthSessionStore({this.pendingTransaction});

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

final class _FakeIdentityApiService implements IdentityApiService {
  _FakeIdentityApiService({this.startLoginHandler, this.syncIdentityHandler});

  final Future<StartLoginResponse> Function(StartLoginRequest request)?
  startLoginHandler;
  final Future<SyncIdentityResponse> Function(
    SyncIdentityRequest request,
    String accessToken,
  )?
  syncIdentityHandler;

  StartLoginRequest? lastStartLoginRequest;

  @override
  Future<StartLoginResponse> startLogin(StartLoginRequest request) {
    lastStartLoginRequest = request;

    final handler = startLoginHandler;
    if (handler == null) {
      throw UnimplementedError('startLoginHandler is not set');
    }

    return handler(request);
  }

  @override
  Future<SyncIdentityResponse> syncIdentity(
    SyncIdentityRequest request, {
    required String accessToken,
  }) {
    final handler = syncIdentityHandler;
    if (handler == null) {
      throw UnimplementedError('syncIdentityHandler is not set');
    }

    return handler(request, accessToken);
  }
}

final class _FakeAuthTokenService implements AuthTokenService {
  _FakeAuthTokenService({
    this.createPendingTransactionHandler,
    this.buildAuthorizationUrlHandler,
    this.exchangeAuthorizationCodeHandler,
  });

  final PendingLoginTransaction Function({
    required Uri authorizationUrl,
    required Uri redirectUri,
  })?
  createPendingTransactionHandler;
  final Uri Function({
    required Uri authorizationUrl,
    required PendingLoginTransaction transaction,
  })?
  buildAuthorizationUrlHandler;
  final Future<AuthTokenSet> Function({
    required PendingLoginTransaction transaction,
    required Uri callbackUrl,
  })?
  exchangeAuthorizationCodeHandler;

  @override
  Uri buildAuthorizationUrl({
    required Uri authorizationUrl,
    required PendingLoginTransaction transaction,
  }) {
    final handler = buildAuthorizationUrlHandler;
    if (handler == null) {
      throw UnimplementedError('buildAuthorizationUrlHandler is not set');
    }

    return handler(
      authorizationUrl: authorizationUrl,
      transaction: transaction,
    );
  }

  @override
  PendingLoginTransaction createPendingTransaction({
    required Uri authorizationUrl,
    required Uri redirectUri,
  }) {
    final handler = createPendingTransactionHandler;
    if (handler == null) {
      throw UnimplementedError('createPendingTransactionHandler is not set');
    }

    return handler(
      authorizationUrl: authorizationUrl,
      redirectUri: redirectUri,
    );
  }

  @override
  Future<AuthTokenSet> exchangeAuthorizationCode({
    required PendingLoginTransaction transaction,
    required Uri callbackUrl,
  }) {
    final handler = exchangeAuthorizationCodeHandler;
    if (handler == null) {
      throw UnimplementedError('exchangeAuthorizationCodeHandler is not set');
    }

    return handler(transaction: transaction, callbackUrl: callbackUrl);
  }

  @override
  Future<LoginSession> refreshAccessToken(LoginSession session) {
    throw UnimplementedError();
  }
}

final class _FakeAuthBrowserService implements AuthBrowserService {
  const _FakeAuthBrowserService();

  @override
  Future<Uri> authenticate(LoginAuthorizationRequest request) async {
    return Uri.parse('meshica-dev://auth/callback?code=code-1&state=state-1');
  }

  @override
  Future<Uri> logout(LogoutAuthorizationRequest request) async {
    return Uri.parse('meshica-dev://auth/logout');
  }
}
