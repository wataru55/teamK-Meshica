import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/data/repository_impl/auth_repository_exception_mapper.dart';
import 'package:meshica_mobile_app/data/repository_impl/auth_repository_mapper.dart';
import 'package:meshica_mobile_app/data/service/auth_access_token_resolver.dart';
import 'package:meshica_mobile_app/data/service/auth_browser_service.dart';
import 'package:meshica_mobile_app/data/service/auth_token_service.dart';
import 'package:meshica_mobile_app/data/service/connect/generated/public/auth/v1/identity.pb.dart';
import 'package:meshica_mobile_app/data/service/identity_api_service.dart';
import 'package:meshica_mobile_app/data/service/local_storage/auth_session_store.dart';
import 'package:meshica_mobile_app/data/service/local_storage/secure_storage_install_guard.dart';
import 'package:meshica_mobile_app/domain/model/auth_identity.dart';
import 'package:meshica_mobile_app/domain/model/login_authorization_request.dart';
import 'package:meshica_mobile_app/domain/model/login_session.dart';
import 'package:meshica_mobile_app/domain/model/logout_authorization_request.dart';
import 'package:meshica_mobile_app/domain/repository_interface/auth_repository.dart';

/// 認証 API、Cognito token endpoint、secure storage を束ねる Repository 実装です。
final class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl({
    required IdentityApiService identityApiService,
    required AuthTokenService tokenService,
    required AuthBrowserService browserService,
    required AuthSessionStore sessionStore,
    required SecureStorageResetter secureStorageResetter,
    required AuthAccessTokenResolver accessTokenResolver,
    required Uri redirectUri,
  }) : _identityApiService = identityApiService,
       _tokenService = tokenService,
       _browserService = browserService,
       _sessionStore = sessionStore,
       _secureStorageResetter = secureStorageResetter,
       _accessTokenResolver = accessTokenResolver,
       _redirectUri = redirectUri;

  final IdentityApiService _identityApiService;
  final AuthTokenService _tokenService;
  final AuthBrowserService _browserService;
  final AuthSessionStore _sessionStore;
  final SecureStorageResetter _secureStorageResetter;
  final AuthAccessTokenResolver _accessTokenResolver;
  final Uri _redirectUri;

  @override
  Future<LoginAuthorizationRequest> startLogin({required String email}) async {
    try {
      final response = await _identityApiService.startLogin(
        StartLoginRequest(email: email),
      );
      final authorizationUrl = _parseUri(
        response.authorizationUrl,
        fieldName: 'authorization_url',
      );
      final transaction = _tokenService.createPendingTransaction(
        authorizationUrl: authorizationUrl,
        redirectUri: _redirectUri,
      );
      final browserUrl = _tokenService.buildAuthorizationUrl(
        authorizationUrl: authorizationUrl,
        transaction: transaction,
      );

      await _sessionStore.writePendingTransaction(transaction);

      return LoginAuthorizationRequest(
        authorizationUrl: browserUrl,
        callbackUrlScheme: _redirectUri.scheme,
      );
    } on Exception catch (e, st) {
      throw mapAuthRepositoryException(e, st);
    }
  }

  @override
  Future<Uri> requestAuthorization(LoginAuthorizationRequest request) async {
    try {
      return await _browserService.authenticate(request);
    } on Exception catch (e, st) {
      await _sessionStore.clearPendingTransaction();
      throw mapAuthRepositoryException(e, st);
    }
  }

  @override
  Future<Uri> requestLogout(LogoutAuthorizationRequest request) async {
    try {
      return await _browserService.logout(request);
    } on Exception catch (e, st) {
      throw mapAuthRepositoryException(e, st);
    }
  }

  @override
  Future<LoginResult> completeAuthorizationCallback(Uri callbackUrl) async {
    try {
      final transaction = await _sessionStore.readPendingTransaction();
      if (transaction == null) {
        throw const AuthException(
          message: 'Pending login transaction missing.',
        );
      }

      final tokenSet = await _tokenService.exchangeAuthorizationCode(
        transaction: transaction,
        callbackUrl: callbackUrl,
      );
      final syncResponse = await _identityApiService.syncIdentity(
        SyncIdentityRequest(),
        accessToken: tokenSet.accessToken,
      );
      if (!syncResponse.hasIdentity()) {
        throw const AuthException(message: 'Synced identity is missing.');
      }

      final identity = syncResponse.identity.toAuthIdentity();
      final session = LoginSession(
        userId: identity.userId,
        accessToken: tokenSet.accessToken,
        refreshToken: tokenSet.refreshToken,
        accessTokenExpiresAt: tokenSet.accessTokenExpiresAt,
        tokenEndpoint: transaction.tokenEndpoint,
        clientId: transaction.clientId,
      );

      await _sessionStore.writeSession(session);
      await _sessionStore.clearPendingTransaction();

      return LoginResult(
        session: session,
        identity: identity,
        isNewUser: syncResponse.isNewUser,
      );
    } on Exception catch (e, st) {
      await _sessionStore.clearPendingTransaction();
      throw mapAuthRepositoryException(e, st);
    }
  }

  @override
  Future<LoginSession?> restoreSession() async {
    try {
      return await _sessionStore.readSession();
    } on Exception catch (e, st) {
      throw mapAuthRepositoryException(e, st);
    }
  }

  @override
  Future<String?> ensureValidAccessToken() async {
    try {
      return await _accessTokenResolver.resolveAccessToken();
    } on Exception catch (e, st) {
      throw mapAuthRepositoryException(e, st);
    }
  }

  @override
  Future<LoginSession> refreshAccessToken(LoginSession session) async {
    try {
      return await _accessTokenResolver.refreshAccessToken(session);
    } on Exception catch (e, st) {
      throw mapAuthRepositoryException(e, st);
    }
  }

  @override
  Future<void> logout() async {
    try {
      await _secureStorageResetter.clearSecureStorageForCurrentInstall();
    } on Exception catch (e, st) {
      throw mapAuthRepositoryException(e, st);
    }
  }

  Uri _parseUri(String value, {required String fieldName}) {
    if (value.isEmpty) {
      throw AuthException(message: '$fieldName is empty.');
    }
    final uri = Uri.tryParse(value);
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
      throw AuthException(message: '$fieldName is invalid.');
    }

    return uri;
  }
}
