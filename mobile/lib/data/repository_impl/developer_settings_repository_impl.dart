import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/core/local_storage/local_storage.dart';
import 'package:meshica_mobile_app/core/local_storage/preferences.dart';
import 'package:meshica_mobile_app/data/service/local_storage/auth_session_storage_key.dart';
import 'package:meshica_mobile_app/data/service/local_storage/preferences_storage_key.dart';
import 'package:meshica_mobile_app/data/service/local_storage/secure_storage_install_guard_key.dart';
import 'package:meshica_mobile_app/domain/model/developer_storage_snapshot.dart';
import 'package:meshica_mobile_app/domain/repository_interface/developer_settings_repository.dart';

const _sessionCredentialKeys = <AuthSessionStorageKey>[
  AuthSessionStorageKey.sessionUserId,
  AuthSessionStorageKey.sessionAccessToken,
  AuthSessionStorageKey.sessionRefreshToken,
  AuthSessionStorageKey.sessionAccessTokenExpiresAt,
  AuthSessionStorageKey.sessionTokenEndpoint,
  AuthSessionStorageKey.sessionClientId,
];

const _pendingAuthFlowKeys = <AuthSessionStorageKey>[
  AuthSessionStorageKey.pendingState,
  AuthSessionStorageKey.pendingCodeVerifier,
  AuthSessionStorageKey.pendingAuthorizationEndpoint,
  AuthSessionStorageKey.pendingTokenEndpoint,
  AuthSessionStorageKey.pendingClientId,
  AuthSessionStorageKey.pendingRedirectUri,
];

/// 既存の storage 抽象だけを使い、開発者画面向けの安全な snapshot を作ります。
final class DeveloperSettingsRepositoryImpl
    implements DeveloperSettingsRepository {
  const DeveloperSettingsRepositoryImpl({
    required PreferencesDataSource preferencesDataSource,
    required SecureStorage secureStorage,
  }) : _preferencesDataSource = preferencesDataSource,
       _secureStorage = secureStorage;

  final PreferencesDataSource _preferencesDataSource;
  final SecureStorage _secureStorage;

  @override
  Future<DeveloperStorageSnapshot> loadStorageSnapshot() async {
    try {
      return _loadStorageSnapshot();
    } on AppException {
      rethrow;
    } on Exception catch (exception, stackTrace) {
      throw UnknownDomainException(
        message: 'Failed to load developer storage snapshot.',
        cause: exception,
        stackTrace: stackTrace,
      );
    }
  }

  @override
  Future<DeveloperStorageSnapshot> setDummyToggleEnabled({
    required bool isEnabled,
  }) async {
    try {
      await _preferencesDataSource.edit((preferences) {
        preferences.setBool(
          PreferencesStorageKey.developerDummyToggleEnabled.value,
          isEnabled,
        );
      });

      return _loadStorageSnapshot();
    } on AppException {
      rethrow;
    } on Exception catch (exception, stackTrace) {
      throw UnknownDomainException(
        message: 'Failed to save developer dummy toggle.',
        cause: exception,
        stackTrace: stackTrace,
      );
    }
  }

  Future<DeveloperStorageSnapshot> _loadStorageSnapshot() async {
    final preferencesSnapshot = await _preferencesDataSource.read();
    final secureStorageGroups = await Future.wait([
      _readAuthSessionCredentialStatus(),
      _readPendingAuthFlowStatus(),
      _readInstallGuardStatus(),
    ]);
    final sessionUserId = await _readSessionUserId();

    return DeveloperStorageSnapshot(
      preferences: _buildPreferenceEntries(preferencesSnapshot),
      secureStorageGroups: secureStorageGroups,
      dummyToggleEnabled:
          preferencesSnapshot.getBool(
            PreferencesStorageKey.developerDummyToggleEnabled.value,
          ) ??
          false,
      sessionUserId: sessionUserId,
    );
  }

  List<DeveloperPreferenceEntry> _buildPreferenceEntries(
    PreferencesSnapshot snapshot,
  ) {
    final entries = [
      for (final entry in snapshot.asMap().entries)
        DeveloperPreferenceEntry(
          key: entry.key,
          type: _resolvePreferenceValueType(entry.value),
          value: _formatPreferenceValue(entry.value),
        ),
    ]..sort((a, b) => a.key.compareTo(b.key));

    return entries;
  }

  DeveloperPreferenceValueType _resolvePreferenceValueType(Object value) {
    return switch (value) {
      bool _ => DeveloperPreferenceValueType.boolValue,
      int _ => DeveloperPreferenceValueType.intValue,
      double _ => DeveloperPreferenceValueType.doubleValue,
      String _ => DeveloperPreferenceValueType.stringValue,
      List<String> _ => DeveloperPreferenceValueType.stringListValue,
      _ => DeveloperPreferenceValueType.unsupported,
    };
  }

  String _formatPreferenceValue(Object value) {
    return switch (value) {
      List<String> _ => '[${value.join(', ')}]',
      _ => value.toString(),
    };
  }

  Future<DeveloperSecureStorageGroupStatus> _readAuthSessionCredentialStatus() {
    return _readSecureStorageGroupStatus(
      group: DeveloperSecureStorageGroup.sessionCredential,
      keys: [for (final key in _sessionCredentialKeys) key.value],
    );
  }

  Future<DeveloperSecureStorageGroupStatus> _readPendingAuthFlowStatus() {
    return _readSecureStorageGroupStatus(
      group: DeveloperSecureStorageGroup.pendingAuthFlow,
      keys: [for (final key in _pendingAuthFlowKeys) key.value],
    );
  }

  Future<DeveloperSecureStorageGroupStatus> _readInstallGuardStatus() {
    return _readSecureStorageGroupStatus(
      group: DeveloperSecureStorageGroup.installGuard,
      keys: [SecureStorageInstallGuardKey.installId.value],
    );
  }

  Future<DeveloperSecureStorageGroupStatus> _readSecureStorageGroupStatus({
    required DeveloperSecureStorageGroup group,
    required List<String> keys,
  }) async {
    try {
      final existsByKey = await Future.wait([
        for (final key in keys) _secureStorage.containsKey(key),
      ]);
      final presentKeyCount = existsByKey.where((exists) => exists).length;

      return DeveloperSecureStorageGroupStatus(
        group: group,
        status: presentKeyCount > 0
            ? DeveloperSecureStoragePresenceStatus.exists
            : DeveloperSecureStoragePresenceStatus.empty,
        presentKeyCount: presentKeyCount,
        totalKeyCount: keys.length,
      );
    } on Exception {
      return DeveloperSecureStorageGroupStatus(
        group: group,
        status: DeveloperSecureStoragePresenceStatus.unknown,
        presentKeyCount: 0,
        totalKeyCount: keys.length,
      );
    }
  }

  Future<String?> _readSessionUserId() async {
    try {
      return _secureStorage.readString(
        AuthSessionStorageKey.sessionUserId.value,
      );
    } on Exception {
      return null;
    }
  }
}
