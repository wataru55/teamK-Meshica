import 'package:meshica_mobile_app/data/repository_impl/fake/mock_repository_latency.dart';
import 'package:meshica_mobile_app/data/service/local_storage/preferences_storage_key.dart';
import 'package:meshica_mobile_app/domain/model/developer_storage_snapshot.dart';
import 'package:meshica_mobile_app/domain/repository_interface/developer_settings_repository.dart';

/// モック起動時に使える開発者画面 Repository の fake 実装です。
final class MockDeveloperSettingsRepository
    implements DeveloperSettingsRepository {
  bool _dummyToggleEnabled;

  MockDeveloperSettingsRepository({bool dummyToggleEnabled = false})
    : _dummyToggleEnabled = dummyToggleEnabled;

  @override
  Future<DeveloperStorageSnapshot> loadStorageSnapshot() async {
    await Future<void>.delayed(mockRepositoryLatency);
    return _buildSnapshot();
  }

  @override
  Future<DeveloperStorageSnapshot> setDummyToggleEnabled({
    required bool isEnabled,
  }) async {
    await Future<void>.delayed(mockRepositoryLatency);
    _dummyToggleEnabled = isEnabled;
    return _buildSnapshot();
  }

  DeveloperStorageSnapshot _buildSnapshot() {
    return DeveloperStorageSnapshot(
      preferences: [
        DeveloperPreferenceEntry(
          key: PreferencesStorageKey.developerDummyToggleEnabled.value,
          type: DeveloperPreferenceValueType.boolValue,
          value: _dummyToggleEnabled.toString(),
        ),
      ],
      secureStorageGroups: const [
        DeveloperSecureStorageGroupStatus(
          group: DeveloperSecureStorageGroup.sessionCredential,
          status: DeveloperSecureStoragePresenceStatus.empty,
          presentKeyCount: 0,
          totalKeyCount: 6,
        ),
        DeveloperSecureStorageGroupStatus(
          group: DeveloperSecureStorageGroup.pendingAuthFlow,
          status: DeveloperSecureStoragePresenceStatus.empty,
          presentKeyCount: 0,
          totalKeyCount: 6,
        ),
        DeveloperSecureStorageGroupStatus(
          group: DeveloperSecureStorageGroup.installGuard,
          status: DeveloperSecureStoragePresenceStatus.empty,
          presentKeyCount: 0,
          totalKeyCount: 1,
        ),
      ],
      dummyToggleEnabled: _dummyToggleEnabled,
    );
  }
}
