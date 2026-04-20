import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:meshica_mobile_app/core/local_storage/local_storage.dart';

/// 機微情報を保存する `FlutterSecureStorage` の実体です。
final flutterSecureStorageProvider = Provider<FlutterSecureStorage>((_) {
  return const FlutterSecureStorage();
});

/// secure storage の抽象をアプリ側へ公開する入口です。
final secureStorageProvider = Provider<SecureStorage>((ref) {
  final flutterSecureStorage = ref.watch(flutterSecureStorageProvider);

  return FlutterSecureStorageAdapter(flutterSecureStorage);
});

/// `FlutterSecureStorage` を使って機微情報を永続化する実装です。
final class FlutterSecureStorageAdapter implements SecureStorage {
  FlutterSecureStorageAdapter(this._flutterSecureStorage);

  final FlutterSecureStorage _flutterSecureStorage;

  @override
  Future<bool> containsKey(String key) {
    return _flutterSecureStorage.containsKey(key: key);
  }

  @override
  Future<String?> readString(String key) {
    return _flutterSecureStorage.read(key: key);
  }

  @override
  Future<Map<String, String>> readAll() {
    return _flutterSecureStorage.readAll();
  }

  @override
  Future<void> writeString(String key, String value) {
    return _flutterSecureStorage.write(key: key, value: value);
  }

  @override
  Future<void> remove(String key) {
    return _flutterSecureStorage.delete(key: key);
  }

  @override
  Future<void> clear() {
    return _flutterSecureStorage.deleteAll();
  }
}
