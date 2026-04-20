import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:meshica_mobile_app/core/local_storage/local_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 起動時に注入される `SharedPreferences` の実体です。
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (_) => throw StateError('SharedPreferences not initialized'),
);

/// 非機密データ向け local storage の入口です。
final preferencesStorageProvider = Provider<PreferencesStorage>((ref) {
  final sharedPreferences = ref.watch(sharedPreferencesProvider);

  return SharedPreferencesStorage(sharedPreferences);
});

/// `SharedPreferences` を使って非機密データを永続化する実装です。
final class SharedPreferencesStorage implements PreferencesStorage {
  SharedPreferencesStorage(this._sharedPreferences);

  final SharedPreferences _sharedPreferences;

  @override
  bool containsKey(String key) => _sharedPreferences.containsKey(key);

  @override
  Map<String, Object> readAll() {
    return <String, Object>{
      for (final key in _sharedPreferences.getKeys()) key: _readValue(key),
    };
  }

  @override
  bool? readBool(String key) => _sharedPreferences.getBool(key);

  @override
  double? readDouble(String key) => _sharedPreferences.getDouble(key);

  @override
  int? readInt(String key) => _sharedPreferences.getInt(key);

  @override
  String? readString(String key) => _sharedPreferences.getString(key);

  @override
  List<String>? readStringList(String key) =>
      _sharedPreferences.getStringList(key);

  @override
  Future<void> writeBool(String key, bool value) {
    return _write(key, () => _sharedPreferences.setBool(key, value));
  }

  @override
  Future<void> writeDouble(String key, double value) {
    return _write(key, () => _sharedPreferences.setDouble(key, value));
  }

  @override
  Future<void> writeInt(String key, int value) {
    return _write(key, () => _sharedPreferences.setInt(key, value));
  }

  @override
  Future<void> writeString(String key, String value) {
    return _write(key, () => _sharedPreferences.setString(key, value));
  }

  @override
  Future<void> writeStringList(String key, List<String> value) {
    return _write(key, () => _sharedPreferences.setStringList(key, value));
  }

  @override
  Future<void> remove(String key) {
    return _write(key, () => _sharedPreferences.remove(key));
  }

  @override
  Future<void> clear() {
    return _write('*', _sharedPreferences.clear);
  }

  Object _readValue(String key) {
    final value = _sharedPreferences.get(key);
    if (value == null) {
      throw StateError('Missing local storage value for key: $key');
    }
    if (value is List<String>) {
      return List<String>.from(value);
    }

    return value;
  }

  /// `SharedPreferences` の書き込み失敗を共通化して扱います。
  Future<void> _write(String key, Future<bool> Function() write) async {
    final isSaved = await write();
    if (!isSaved) {
      throw StateError('Failed to persist local storage value for key: $key');
    }
  }
}
