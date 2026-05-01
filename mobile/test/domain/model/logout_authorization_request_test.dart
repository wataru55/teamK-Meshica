import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/domain/model/logout_authorization_request.dart';

void main() {
  group('正常系', () {
    test('Cognito Hosted UI logout URLを組み立てる', () {
      final request = LogoutAuthorizationRequest.cognitoHostedUi(
        cognitoBaseUrl: Uri.parse('https://auth.example.com'),
        clientId: 'client-1',
        logoutUri: Uri.parse('meshica-dev://auth/logout'),
      );

      expect(request.callbackUrlScheme, 'meshica-dev');
      expect(request.logoutUrl.scheme, 'https');
      expect(request.logoutUrl.host, 'auth.example.com');
      expect(request.logoutUrl.path, '/logout');
      expect(request.logoutUrl.queryParameters['client_id'], 'client-1');
      expect(
        request.logoutUrl.queryParameters['logout_uri'],
        'meshica-dev://auth/logout',
      );
      expect(
        request.logoutUrl.toString(),
        contains('logout_uri=meshica-dev%3A%2F%2Fauth%2Flogout'),
      );
    });
  });

  group('異常系', () {
    test('Cognito base URLが不正ならFormatExceptionを投げる', () {
      expect(
        () => LogoutAuthorizationRequest.cognitoHostedUi(
          cognitoBaseUrl: Uri.parse('not-a-url'),
          clientId: 'client-1',
          logoutUri: Uri.parse('meshica-dev://auth/logout'),
        ),
        throwsA(isA<FormatException>()),
      );
    });

    test('clientIdが空ならFormatExceptionを投げる', () {
      expect(
        () => LogoutAuthorizationRequest.cognitoHostedUi(
          cognitoBaseUrl: Uri.parse('https://auth.example.com'),
          clientId: ' ',
          logoutUri: Uri.parse('meshica-dev://auth/logout'),
        ),
        throwsA(isA<FormatException>()),
      );
    });
  });
}
