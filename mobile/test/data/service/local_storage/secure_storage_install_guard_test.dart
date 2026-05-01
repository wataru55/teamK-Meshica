import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/core/local_storage/local_storage.dart';
import 'package:meshica_mobile_app/data/service/local_storage/preferences_storage_key.dart';
import 'package:meshica_mobile_app/data/service/local_storage/secure_storage_install_guard.dart';
import 'package:meshica_mobile_app/data/service/local_storage/secure_storage_install_guard_key.dart';
import 'package:meshica_mobile_app/data/service/local_storage/shared_preferences_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('正常系', () {
    test('install id未保存の初回起動では既存値を消さずinstall idを保存する', () async {
      final preferencesStorage = await _createPreferencesStorage();
      final secureStorage = _InMemorySecureStorage({'legacy_token': 'token'});
      final guard = SecureStorageInstallGuard(
        preferencesStorage: preferencesStorage,
        secureStorage: secureStorage,
        createInstallId: () => 'install-1',
      );

      await guard.ensureInitialized();

      expect(await secureStorage.readAll(), <String, String>{
        'legacy_token': 'token',
        SecureStorageInstallGuardKey.installId.value: 'install-1',
      });
      expect(
        preferencesStorage.readString(
          PreferencesStorageKey.secureStorageInstallGuardInstallId.value,
        ),
        'install-1',
      );
      expect(secureStorage.clearCount, 0);

      await guard.ensureInitialized();

      expect(secureStorage.clearCount, 0);
    });

    test('再インストール後はsecure storageを削除してinstall idを更新する', () async {
      final preferencesStorage = await _createPreferencesStorage();
      final secureStorage = _InMemorySecureStorage({
        'legacy_token': 'token',
        SecureStorageInstallGuardKey.installId.value: 'old-install',
      });
      final guard = SecureStorageInstallGuard(
        preferencesStorage: preferencesStorage,
        secureStorage: secureStorage,
        createInstallId: () => 'new-install',
      );

      await guard.ensureInitialized();

      expect(await secureStorage.readAll(), <String, String>{
        SecureStorageInstallGuardKey.installId.value: 'new-install',
      });
      expect(
        preferencesStorage.readString(
          PreferencesStorageKey.secureStorageInstallGuardInstallId.value,
        ),
        'new-install',
      );
      expect(secureStorage.clearCount, 1);
    });

    test('現在installのsecure storage削除ではinstall idを維持する', () async {
      final preferencesStorage = await _createPreferencesStorage({
        PreferencesStorageKey.secureStorageInstallGuardInstallId.value:
            'install-1',
      });
      final secureStorage = _InMemorySecureStorage({
        'legacy_token': 'token',
        SecureStorageInstallGuardKey.installId.value: 'install-1',
      });
      final guard = SecureStorageInstallGuard(
        preferencesStorage: preferencesStorage,
        secureStorage: secureStorage,
        createInstallId: () => 'unused-install',
      );

      await guard.clearSecureStorageForCurrentInstall();

      expect(await secureStorage.readAll(), <String, String>{
        SecureStorageInstallGuardKey.installId.value: 'install-1',
      });
      expect(
        preferencesStorage.readString(
          PreferencesStorageKey.secureStorageInstallGuardInstallId.value,
        ),
        'install-1',
      );
      expect(secureStorage.clearCount, 1);
    });

    test('install id未保存のsecure storage削除ではinstall idを作成する', () async {
      final preferencesStorage = await _createPreferencesStorage();
      final secureStorage = _InMemorySecureStorage({'legacy_token': 'token'});
      final guard = SecureStorageInstallGuard(
        preferencesStorage: preferencesStorage,
        secureStorage: secureStorage,
        createInstallId: () => 'install-1',
      );

      await guard.clearSecureStorageForCurrentInstall();

      expect(await secureStorage.readAll(), <String, String>{
        SecureStorageInstallGuardKey.installId.value: 'install-1',
      });
      expect(
        preferencesStorage.readString(
          PreferencesStorageKey.secureStorageInstallGuardInstallId.value,
        ),
        'install-1',
      );
      expect(secureStorage.clearCount, 1);
    });

    test('同じinstall idが保存済みならsecure storageを削除しない', () async {
      final preferencesStorage = await _createPreferencesStorage({
        PreferencesStorageKey.secureStorageInstallGuardInstallId.value:
            'install-1',
      });
      final secureStorage = _InMemorySecureStorage({
        'new_token': 'token',
        SecureStorageInstallGuardKey.installId.value: 'install-1',
      });
      final guard = SecureStorageInstallGuard(
        preferencesStorage: preferencesStorage,
        secureStorage: secureStorage,
        createInstallId: () => 'unused-install',
      );

      await guard.ensureInitialized();

      expect(await secureStorage.readAll(), <String, String>{
        'new_token': 'token',
        SecureStorageInstallGuardKey.installId.value: 'install-1',
      });
      expect(secureStorage.clearCount, 0);
    });
  });
}

Future<SharedPreferencesStorage> _createPreferencesStorage([
  Map<String, Object> initialValues = const <String, Object>{},
]) async {
  SharedPreferences.setMockInitialValues(initialValues);
  final sharedPreferences = await SharedPreferences.getInstance();

  return SharedPreferencesStorage(sharedPreferences);
}

final class _InMemorySecureStorage implements SecureStorage {
  _InMemorySecureStorage([Map<String, String>? initialValues])
    : _values = {...?initialValues};

  final Map<String, String> _values;
  var clearCount = 0;

  @override
  Future<void> clear() async {
    clearCount++;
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
