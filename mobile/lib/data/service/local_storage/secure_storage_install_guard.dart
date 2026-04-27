import 'dart:math';

import 'package:meshica_mobile_app/core/local_storage/local_storage.dart';
import 'package:meshica_mobile_app/data/service/local_storage/preferences_storage_key.dart';
import 'package:meshica_mobile_app/data/service/local_storage/secure_storage_install_guard_key.dart';

typedef InstallIdFactory = String Function();

/// 再インストール後に iOS Keychain へ残る secure storage 値を初回起動で削除します。
final class SecureStorageInstallGuard {
  SecureStorageInstallGuard({
    required PreferencesStorage preferencesStorage,
    required SecureStorage secureStorage,
    InstallIdFactory? createInstallId,
  }) : _preferencesStorage = preferencesStorage,
       _secureStorage = secureStorage,
       _createInstallId = createInstallId ?? _createRandomInstallId;

  final PreferencesStorage _preferencesStorage;
  final SecureStorage _secureStorage;
  final InstallIdFactory _createInstallId;

  /// 再インストール時だけ secure storage を削除し、現在の install id を保存します。
  Future<void> ensureInitialized() async {
    final preferencesInstallIdKey =
        PreferencesStorageKey.secureStorageInstallGuardInstallId.value;
    final secureInstallIdKey = SecureStorageInstallGuardKey.installId.value;
    final preferencesInstallId = _preferencesStorage.readString(
      preferencesInstallIdKey,
    );
    final secureInstallId = await _secureStorage.readString(secureInstallIdKey);

    if (preferencesInstallId != null &&
        preferencesInstallId == secureInstallId) {
      return;
    }

    if (preferencesInstallId == null && secureInstallId == null) {
      await _writeInstallId(_createInstallId());
      return;
    }

    if (preferencesInstallId != null && secureInstallId == null) {
      await _secureStorage.writeString(
        secureInstallIdKey,
        preferencesInstallId,
      );
      return;
    }

    await _secureStorage.clear();
    await _writeInstallId(_createInstallId());
  }

  Future<void> _writeInstallId(String installId) async {
    await _secureStorage.writeString(
      SecureStorageInstallGuardKey.installId.value,
      installId,
    );
    await _preferencesStorage.writeString(
      PreferencesStorageKey.secureStorageInstallGuardInstallId.value,
      installId,
    );
  }
}

String _createRandomInstallId() {
  final random = Random.secure();

  return List<int>.generate(
    16,
    (_) => random.nextInt(256),
  ).map((value) => value.toRadixString(16).padLeft(2, '0')).join();
}
