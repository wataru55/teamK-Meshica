import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/core/local_storage/local_storage.dart';
import 'package:meshica_mobile_app/data/service/local_storage/auth_session_store.dart';
import 'package:meshica_mobile_app/domain/model/login_session.dart';

void main() {
  group('正常系', () {
    test('sessionを保存して読み戻せる', () async {
      final storage = _InMemorySecureStorage();
      final store = SecureStorageAuthSessionStore(storage);
      final session = LoginSession(
        userId: 'user-1',
        accessToken: 'access-token',
        refreshToken: 'refresh-token',
        accessTokenExpiresAt: DateTime.utc(2026, 4, 27, 12),
        tokenEndpoint: Uri.parse('https://auth.example.com/oauth2/token'),
        clientId: 'client-1',
      );

      await store.writeSession(session);
      final restoredSession = await store.readSession();

      expect(restoredSession, session);
    });
  });

  group('異常系', () {
    test('不完全なsessionは削除して未ログインとして扱う', () async {
      final storage = _InMemorySecureStorage({
        'auth.session.user_id': 'user-1',
        'auth.session.access_token': 'access-token',
      });
      final store = SecureStorageAuthSessionStore(storage);

      final session = await store.readSession();

      expect(session, isNull);
      expect(await storage.readAll(), isEmpty);
    });
  });
}

final class _InMemorySecureStorage implements SecureStorage {
  _InMemorySecureStorage([Map<String, String>? initialValues])
    : _values = {...?initialValues};

  final Map<String, String> _values;

  @override
  Future<void> clear() async {
    _values.clear();
  }

  @override
  Future<bool> containsKey(String key) async {
    return _values.containsKey(key);
  }

  @override
  Future<Map<String, String>> readAll() async {
    return {..._values};
  }

  @override
  Future<String?> readString(String key) async {
    return _values[key];
  }

  @override
  Future<void> remove(String key) async {
    _values.remove(key);
  }

  @override
  Future<void> writeString(String key, String value) async {
    _values[key] = value;
  }
}
