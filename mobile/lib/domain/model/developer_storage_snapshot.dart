import 'package:freezed_annotation/freezed_annotation.dart';

part 'developer_storage_snapshot.freezed.dart';

/// 開発者画面で表示する Preferences / SecureStorage の snapshot です。
@freezed
abstract class DeveloperStorageSnapshot with _$DeveloperStorageSnapshot {
  const DeveloperStorageSnapshot._();

  /// local storage と secure storage の安全な表示値だけを保持します。
  const factory DeveloperStorageSnapshot({
    required List<DeveloperPreferenceEntry> preferences,
    required List<DeveloperSecureStorageGroupStatus> secureStorageGroups,
    required bool dummyToggleEnabled,
    String? sessionUserId,
  }) = _DeveloperStorageSnapshot;
}

/// `PreferencesStorage` の 1 key-value を表示するための値です。
@freezed
abstract class DeveloperPreferenceEntry with _$DeveloperPreferenceEntry {
  const factory DeveloperPreferenceEntry({
    required String key,
    required DeveloperPreferenceValueType type,
    required String value,
  }) = _DeveloperPreferenceEntry;
}

/// `PreferencesStorage` の値種別です。
enum DeveloperPreferenceValueType {
  boolValue,
  intValue,
  doubleValue,
  stringValue,
  stringListValue,
  unsupported,
}

/// 開発者画面で確認する secure storage の既知 key group です。
enum DeveloperSecureStorageGroup {
  sessionCredential,
  pendingAuthFlow,
  installGuard,
}

/// secure storage の既知 key group の presence です。
enum DeveloperSecureStoragePresenceStatus {
  exists,
  empty,
  unknown,
}

/// secure storage の raw 値を出さず、group 単位の状態だけを表します。
@freezed
abstract class DeveloperSecureStorageGroupStatus
    with _$DeveloperSecureStorageGroupStatus {
  const factory DeveloperSecureStorageGroupStatus({
    required DeveloperSecureStorageGroup group,
    required DeveloperSecureStoragePresenceStatus status,
    required int presentKeyCount,
    required int totalKeyCount,
  }) = _DeveloperSecureStorageGroupStatus;
}
