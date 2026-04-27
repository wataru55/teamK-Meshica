import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/data/service/auth_token_service_oauth2.dart';

void main() {
  group('正常系', () {
    test('認可URLからtoken endpointとclient idを導出しmobile管理queryを付与する', () {
      final service = OAuth2AuthTokenService(random: Random(1));
      final authorizationUrl = Uri.parse(
        'https://auth.example.com/oauth2/authorize?client_id=client-1&response_type=code&identity_provider=ca',
      );

      final transaction = service.createPendingTransaction(
        authorizationUrl: authorizationUrl,
        redirectUri: Uri.parse('meshica-dev://auth/callback'),
      );
      final browserUrl = service.buildAuthorizationUrl(
        authorizationUrl: authorizationUrl,
        transaction: transaction,
      );

      expect(
        transaction.tokenEndpoint.toString(),
        'https://auth.example.com/oauth2/token',
      );
      expect(transaction.clientId, 'client-1');
      expect(transaction.state, hasLength(43));
      expect(transaction.codeVerifier, hasLength(128));
      expect(browserUrl.queryParameters['identity_provider'], 'ca');
      expect(browserUrl.queryParameters['scope'], isNull);
      expect(
        browserUrl.queryParameters['redirect_uri'],
        'meshica-dev://auth/callback',
      );
      expect(browserUrl.queryParameters['state'], transaction.state);
      expect(browserUrl.queryParameters['code_challenge'], isNotEmpty);
      expect(browserUrl.queryParameters['code_challenge_method'], 'S256');
    });
  });

  group('異常系', () {
    test('server返却URLにmobile管理queryが含まれていたら認証失敗にする', () {
      final service = OAuth2AuthTokenService(random: Random(1));
      final authorizationUrl = Uri.parse(
        'https://auth.example.com/oauth2/authorize?client_id=client-1&state=server-state',
      );
      final transaction = service.createPendingTransaction(
        authorizationUrl: authorizationUrl,
        redirectUri: Uri.parse('meshica-dev://auth/callback'),
      );

      expect(
        () => service.buildAuthorizationUrl(
          authorizationUrl: authorizationUrl,
          transaction: transaction,
        ),
        throwsA(isA<AuthException>()),
      );
    });
  });
}
