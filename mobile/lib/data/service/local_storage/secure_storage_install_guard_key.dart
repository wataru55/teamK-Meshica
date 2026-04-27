import 'package:meshica_mobile_app/data/service/local_storage/local_storage_key.dart';

/// `SecureStorageInstallGuard` が secure storage に保存する key です。
enum SecureStorageInstallGuardKey with LocalStorageKey {
  installId
  ;

  @override
  String get value {
    return switch (this) {
      SecureStorageInstallGuardKey.installId =>
        'secure_storage.install_guard.install_id',
    };
  }
}
