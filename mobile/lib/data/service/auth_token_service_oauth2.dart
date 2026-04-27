import 'dart:math';

import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/data/service/auth_random_string_generator.dart';
import 'package:meshica_mobile_app/data/service/auth_token_service.dart';
import 'package:meshica_mobile_app/data/service/mobile_owned_authorization_parameter.dart';
import 'package:meshica_mobile_app/domain/model/login_session.dart';
import 'package:meshica_mobile_app/domain/model/pending_login_transaction.dart';
import 'package:oauth2/oauth2.dart' as oauth2;

/// `oauth2` package を使って PKCE と Cognito token exchange を扱う service です。
///
/// Cognito token endpoint への HTTP request は Dio ではなく、`oauth2` package の
/// `AuthorizationCodeGrant` / `Credentials.refresh` に委譲します。
final class OAuth2AuthTokenService implements AuthTokenService {
  OAuth2AuthTokenService({Random? random, AuthRandomStringGenerator? generator})
    : _generator = generator ?? AuthRandomStringGenerator(random: random);

  final AuthRandomStringGenerator _generator;

  @override
  PendingLoginTransaction createPendingTransaction({
    required Uri authorizationUrl,
    required Uri redirectUri,
  }) {
    final tokenEndpoint = resolveCognitoTokenEndpoint(authorizationUrl);
    final clientId = resolveCognitoClientId(authorizationUrl);

    return PendingLoginTransaction(
      state: _generator.generate(AuthRandomStringPurpose.state),
      codeVerifier: _generator.generate(AuthRandomStringPurpose.codeVerifier),
      authorizationEndpoint: authorizationUrl,
      tokenEndpoint: tokenEndpoint,
      clientId: clientId,
      redirectUri: redirectUri,
    );
  }

  @override
  Uri buildAuthorizationUrl({
    required Uri authorizationUrl,
    required PendingLoginTransaction transaction,
  }) {
    _validateMobileOwnedParametersAreAbsent(authorizationUrl);

    // oauth2 package に PKCE / state query を生成させ、server 返却 URL へ後から合流する。
    final grant = _createGrant(transaction);
    final generatedUrl = grant.getAuthorizationUrl(
      transaction.redirectUri,
      state: transaction.state,
    );
    grant.close();

    final mergedQueryParameters = <String, Object>{
      for (final entry in authorizationUrl.queryParametersAll.entries)
        entry.key: entry.value.length == 1 ? entry.value.single : entry.value,
    };

    for (final parameter in MobileOwnedAuthorizationParameter.values) {
      final value = generatedUrl.queryParameters[parameter.key];
      if (value == null || value.isEmpty) {
        throw AuthException(
          message:
              'Missing generated authorization parameter: ${parameter.key}',
        );
      }
      mergedQueryParameters[parameter.key] = value;
    }

    return authorizationUrl.replace(queryParameters: mergedQueryParameters);
  }

  @override
  Future<AuthTokenSet> exchangeAuthorizationCode({
    required PendingLoginTransaction transaction,
    required Uri callbackUrl,
  }) async {
    final grant = _createGrant(transaction);
    // handleAuthorizationResponse が保存済み state / code verifier を検証できるよう、
    // callback 処理前に同じ grant へ認可 URL 生成を通しておく。
    grant.getAuthorizationUrl(
      transaction.redirectUri,
      state: transaction.state,
    );

    try {
      final client = await grant.handleAuthorizationResponse(
        callbackUrl.queryParameters,
      );
      final credentials = client.credentials;
      final refreshToken = credentials.refreshToken;
      final expiration = credentials.expiration;
      client.close();

      if (refreshToken == null || refreshToken.isEmpty) {
        throw const AuthException(message: 'Refresh token is missing.');
      }
      if (expiration == null) {
        throw const AuthException(
          message: 'Access token expiration is missing.',
        );
      }

      return AuthTokenSet(
        accessToken: credentials.accessToken,
        refreshToken: refreshToken,
        accessTokenExpiresAt: expiration.toUtc(),
      );
    } finally {
      grant.close();
    }
  }

  @override
  Future<LoginSession> refreshAccessToken(LoginSession session) async {
    // Refresh Token grant は oauth2.Credentials に session metadata を復元して実行する。
    final credentials = oauth2.Credentials(
      session.accessToken,
      refreshToken: session.refreshToken,
      tokenEndpoint: session.tokenEndpoint,
      expiration: session.accessTokenExpiresAt,
    );
    final refreshedCredentials = await credentials.refresh(
      identifier: session.clientId,
      basicAuth: false,
    );
    final expiration = refreshedCredentials.expiration;
    if (expiration == null) {
      throw const AuthException(message: 'Access token expiration is missing.');
    }

    return session.copyWith(
      accessToken: refreshedCredentials.accessToken,
      refreshToken: refreshedCredentials.refreshToken ?? session.refreshToken,
      accessTokenExpiresAt: expiration.toUtc(),
    );
  }

  /// Cognito の `/oauth2/authorize` URL から `/oauth2/token` を導出します。
  Uri resolveCognitoTokenEndpoint(Uri authorizationUrl) {
    if (!authorizationUrl.hasScheme || authorizationUrl.host.isEmpty) {
      throw const AuthException(message: 'Invalid authorization URL.');
    }
    if (authorizationUrl.path != '/oauth2/authorize') {
      throw AuthException(
        message: 'Unsupported authorization path: ${authorizationUrl.path}',
      );
    }

    return Uri(
      scheme: authorizationUrl.scheme,
      userInfo: authorizationUrl.userInfo,
      host: authorizationUrl.host,
      port: authorizationUrl.hasPort ? authorizationUrl.port : null,
      path: '/oauth2/token',
    );
  }

  /// Cognito 認可 URL の `client_id` を session metadata として取り出します。
  String resolveCognitoClientId(Uri authorizationUrl) {
    final clientId = authorizationUrl.queryParameters['client_id'];
    if (clientId == null || clientId.isEmpty) {
      throw const AuthException(message: 'client_id is missing.');
    }

    return clientId;
  }

  oauth2.AuthorizationCodeGrant _createGrant(
    PendingLoginTransaction transaction,
  ) {
    return oauth2.AuthorizationCodeGrant(
      transaction.clientId,
      transaction.authorizationEndpoint,
      transaction.tokenEndpoint,
      basicAuth: false,
      codeVerifier: transaction.codeVerifier,
    );
  }

  void _validateMobileOwnedParametersAreAbsent(Uri authorizationUrl) {
    final duplicatedKeys = MobileOwnedAuthorizationParameter.values
        .map((parameter) => parameter.key)
        .where(authorizationUrl.queryParametersAll.containsKey)
        .toList(growable: false);
    if (duplicatedKeys.isNotEmpty) {
      throw AuthException(
        message:
            'Authorization URL already contains mobile-owned parameters: ${duplicatedKeys.join(', ')}',
      );
    }
  }
}
