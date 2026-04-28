import 'package:meshica_mobile_app/data/service/local_storage/local_storage_key.dart';

/// `PreferencesStorage` が所有する key です。
enum PreferencesStorageKey with LocalStorageKey {
  secureStorageInstallGuardInstallId,
  developerDummyToggleEnabled
  ;

  @override
  String get value {
    return switch (this) {
      PreferencesStorageKey.secureStorageInstallGuardInstallId =>
        'secure_storage.install_guard.install_id',
      PreferencesStorageKey.developerDummyToggleEnabled =>
        'developer.dummy_toggle.enabled',
    };
  }
}
