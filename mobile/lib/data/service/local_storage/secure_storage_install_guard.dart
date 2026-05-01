import 'dart:math';

import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:meshica_mobile_app/core/local_storage/local_storage.dart';
import 'package:meshica_mobile_app/data/service/local_storage/flutter_secure_storage_adapter.dart';
import 'package:meshica_mobile_app/data/service/local_storage/preferences_storage_key.dart';
import 'package:meshica_mobile_app/data/service/local_storage/secure_storage_install_guard_key.dart';
import 'package:meshica_mobile_app/data/service/local_storage/shared_preferences_storage.dart';

typedef InstallIdFactory = String Function();

/// secure storage 全体を現在 install として安全に削除する契約です。
abstract interface class SecureStorageResetter {
  Future<void> clearSecureStorageForCurrentInstall();
}

/// 再インストール検出と同じ secure storage resetter を返します。
final secureStorageInstallGuardProvider = Provider<SecureStorageInstallGuard>((
  ref,
) {
  return SecureStorageInstallGuard(
    preferencesStorage: ref.watch(preferencesStorageProvider),
    secureStorage: ref.watch(secureStorageProvider),
  );
});

/// 再インストール後に iOS Keychain へ残る secure storage 値を初回起動で削除します。
final class SecureStorageInstallGuard implements SecureStorageResetter {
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

    await _clearSecureStorageWithInstallId(_createInstallId());
  }

  /// 現在 install のまま secure storage 全体を削除し、install guard key だけ復元します。
  @override
  Future<void> clearSecureStorageForCurrentInstall() async {
    final installId =
        _preferencesStorage.readString(
          PreferencesStorageKey.secureStorageInstallGuardInstallId.value,
        ) ??
        _createInstallId();

    await _clearSecureStorageWithInstallId(installId);
  }

  Future<void> _clearSecureStorageWithInstallId(String installId) async {
    await _secureStorage.clear();
    await _writeInstallId(installId);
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
