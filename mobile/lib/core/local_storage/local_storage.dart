/// 端末内に保存する非機密な key-value ストレージの抽象です。
abstract interface class PreferencesStorage {
  bool containsKey(String key);

  Map<String, Object> readAll();

  bool? readBool(String key);

  double? readDouble(String key);

  int? readInt(String key);

  String? readString(String key);

  List<String>? readStringList(String key);

  Future<void> writeBool(String key, bool value);

  Future<void> writeDouble(String key, double value);

  Future<void> writeInt(String key, int value);

  Future<void> writeString(String key, String value);

  Future<void> writeStringList(String key, List<String> value);

  Future<void> remove(String key);

  Future<void> clear();
}

/// セッション情報などの機微情報を保存する secure storage の抽象です。
abstract interface class SecureStorage {
  Future<bool> containsKey(String key);

  Future<String?> readString(String key);

  Future<Map<String, String>> readAll();

  Future<void> writeString(String key, String value);

  Future<void> remove(String key);

  Future<void> clear();
}
