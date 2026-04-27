import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/domain/model/login_session.dart';

void main() {
  group('正常系', () {
    test('Access Token の期限前は有効として扱う', () {
      final now = DateTime.utc(2026, 4, 27, 12);
      final session = _createSession(
        accessTokenExpiresAt: now.add(const Duration(minutes: 10)),
      );

      expect(session.isAccessTokenValidAt(now), isTrue);
    });

    test('期限前 refresh の猶予外なら refresh 不要として扱う', () {
      final now = DateTime.utc(2026, 4, 27, 12);
      final session = _createSession(
        accessTokenExpiresAt: now.add(const Duration(minutes: 6)),
      );

      expect(session.shouldRefreshAccessTokenAt(now), isFalse);
    });

    test('期限前 refresh の猶予内なら refresh 対象として扱う', () {
      final now = DateTime.utc(2026, 4, 27, 12);
      final session = _createSession(
        accessTokenExpiresAt: now.add(const Duration(minutes: 5)),
      );

      expect(session.shouldRefreshAccessTokenAt(now), isTrue);
    });
  });

  group('異常系', () {
    test('Access Token の期限後は無効として扱う', () {
      final now = DateTime.utc(2026, 4, 27, 12);
      final session = _createSession(
        accessTokenExpiresAt: now.subtract(const Duration(seconds: 1)),
      );

      expect(session.isAccessTokenValidAt(now), isFalse);
      expect(session.shouldRefreshAccessTokenAt(now), isTrue);
    });
  });
}

LoginSession _createSession({required DateTime accessTokenExpiresAt}) =>
    LoginSession(
      userId: 'user-1',
      accessToken: 'access-token',
      refreshToken: 'refresh-token',
      accessTokenExpiresAt: accessTokenExpiresAt,
      tokenEndpoint: Uri.parse('https://example.com/oauth2/token'),
      clientId: 'client-id',
    );
