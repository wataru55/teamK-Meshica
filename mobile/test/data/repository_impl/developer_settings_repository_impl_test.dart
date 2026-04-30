import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/core/local_storage/local_storage.dart';
import 'package:meshica_mobile_app/data/repository_impl/developer_settings_repository_impl.dart';
import 'package:meshica_mobile_app/data/service/local_storage/auth_session_storage_key.dart';
import 'package:meshica_mobile_app/data/service/local_storage/preferences_data_source.dart';
import 'package:meshica_mobile_app/data/service/local_storage/preferences_storage_key.dart';
import 'package:meshica_mobile_app/data/service/local_storage/shared_preferences_storage.dart';
import 'package:meshica_mobile_app/domain/model/developer_storage_snapshot.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('正常系', () {
    test('PreferencesStorage と SecureStorage の安全な snapshot を返す', () async {
      final harness = await _createHarness({
        'feature.flag': true,
        PreferencesStorageKey.developerDummyToggleEnabled.value: true,
      });
      addTearDown(harness.dataSource.dispose);
      await harness.secureStorage.writeString(
        AuthSessionStorageKey.sessionUserId.value,
        'user-1',
      );
      await harness.secureStorage.writeString(
        AuthSessionStorageKey.sessionAccessToken.value,
        'secret-access-token',
      );

      final snapshot = await harness.repository.loadStorageSnapshot();

      expect(snapshot.dummyToggleEnabled, isTrue);
      expect(snapshot.sessionUserId, 'user-1');
      expect(
        snapshot.preferences,
        contains(
          const DeveloperPreferenceEntry(
            key: 'feature.flag',
            type: DeveloperPreferenceValueType.boolValue,
            value: 'true',
          ),
        ),
      );
      expect(
        snapshot.secureStorageGroups.firstWhere(
          (group) =>
              group.group == DeveloperSecureStorageGroup.sessionCredential,
        ),
        const DeveloperSecureStorageGroupStatus(
          group: DeveloperSecureStorageGroup.sessionCredential,
          status: DeveloperSecureStoragePresenceStatus.exists,
          presentKeyCount: 2,
          totalKeyCount: 6,
        ),
      );
      expect(harness.secureStorage.didCallReadAll, isFalse);
    });

    test('dummy toggle 保存後に PreferencesStorage と snapshot へ反映する', () async {
      final harness = await _createHarness({});
      addTearDown(harness.dataSource.dispose);

      final snapshot = await harness.repository.setDummyToggleEnabled(
        isEnabled: true,
      );

      expect(snapshot.dummyToggleEnabled, isTrue);
      expect(
        harness.preferencesStorage.readBool(
          PreferencesStorageKey.developerDummyToggleEnabled.value,
        ),
        isTrue,
      );
    });
  });
}

Future<_Harness> _createHarness(Map<String, Object> initialValues) async {
  SharedPreferences.setMockInitialValues(initialValues);
  final sharedPreferences = await SharedPreferences.getInstance();
  final preferencesStorage = SharedPreferencesStorage(sharedPreferences);
  final dataSource = PreferencesDataSourceImpl(preferencesStorage);
  final secureStorage = _FakeSecureStorage();
  final repository = DeveloperSettingsRepositoryImpl(
    preferencesDataSource: dataSource,
    secureStorage: secureStorage,
  );

  return _Harness(
    preferencesStorage: preferencesStorage,
    dataSource: dataSource,
    secureStorage: secureStorage,
    repository: repository,
  );
}

final class _Harness {
  const _Harness({
    required this.preferencesStorage,
    required this.dataSource,
    required this.secureStorage,
    required this.repository,
  });

  final SharedPreferencesStorage preferencesStorage;
  final PreferencesDataSourceImpl dataSource;
  final _FakeSecureStorage secureStorage;
  final DeveloperSettingsRepositoryImpl repository;
}

final class _FakeSecureStorage implements SecureStorage {
  final Map<String, String> _values = {};
  var didCallReadAll = false;

  @override
  Future<bool> containsKey(String key) async {
    return _values.containsKey(key);
  }

  @override
  Future<String?> readString(String key) async {
    return _values[key];
  }

  @override
  Future<Map<String, String>> readAll() {
    didCallReadAll = true;
    throw StateError('SecureStorage.readAll must not be used.');
  }

  @override
  Future<void> writeString(String key, String value) async {
    _values[key] = value;
  }

  @override
  Future<void> remove(String key) async {
    _values.remove(key);
  }

  @override
  Future<void> clear() async {
    _values.clear();
  }
}
