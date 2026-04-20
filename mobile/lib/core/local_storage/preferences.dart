import 'dart:async';

/// feature ごとの preferences store が依存する、stream 対応の local storage 入口です。
abstract interface class PreferencesDataSource {
  Future<PreferencesSnapshot> read();

  Stream<PreferencesSnapshot> watch();

  Future<void> edit(void Function(MutablePreferences preferences) action);
}

/// local storage に保存された non-sensitive な preferences の snapshot です。
final class PreferencesSnapshot {
  PreferencesSnapshot._(Map<String, Object> values)
    : _values = Map.unmodifiable(_copyPreferenceValues(values));

  factory PreferencesSnapshot.fromMap(Map<String, Object> values) {
    return PreferencesSnapshot._(values);
  }

  final Map<String, Object> _values;

  bool containsKey(String key) => _values.containsKey(key);

  bool? getBool(String key) {
    final value = _values[key];
    return value is bool ? value : null;
  }

  double? getDouble(String key) {
    final value = _values[key];
    return value is double ? value : null;
  }

  int? getInt(String key) {
    final value = _values[key];
    return value is int ? value : null;
  }

  String? getString(String key) {
    final value = _values[key];
    return value is String ? value : null;
  }

  List<String>? getStringList(String key) {
    final value = _values[key];
    return value is List<String> ? List<String>.unmodifiable(value) : null;
  }

  Map<String, Object> asMap() {
    return Map<String, Object>.unmodifiable(_copyPreferenceValues(_values));
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! PreferencesSnapshot) {
      return false;
    }
    if (_values.length != other._values.length) {
      return false;
    }

    for (final entry in _values.entries) {
      if (!other._values.containsKey(entry.key)) {
        return false;
      }
      if (!arePreferenceValuesEqual(entry.value, other._values[entry.key])) {
        return false;
      }
    }

    return true;
  }

  @override
  int get hashCode {
    return Object.hashAllUnordered(
      _values.entries.map(
        (entry) => Object.hash(entry.key, _preferenceValueHash(entry.value)),
      ),
    );
  }
}

/// `PreferencesSnapshot` を編集するための mutable view です。
final class MutablePreferences {
  MutablePreferences.from(PreferencesSnapshot snapshot)
    : _values = _copyPreferenceValues(snapshot._values);

  final Map<String, Object> _values;

  bool containsKey(String key) => _values.containsKey(key);

  bool? getBool(String key) {
    final value = _values[key];
    return value is bool ? value : null;
  }

  double? getDouble(String key) {
    final value = _values[key];
    return value is double ? value : null;
  }

  int? getInt(String key) {
    final value = _values[key];
    return value is int ? value : null;
  }

  String? getString(String key) {
    final value = _values[key];
    return value is String ? value : null;
  }

  List<String>? getStringList(String key) {
    final value = _values[key];
    return value is List<String> ? List<String>.from(value) : null;
  }

  void setBool(String key, bool value) {
    _values[key] = value;
  }

  void setDouble(String key, double value) {
    _values[key] = value;
  }

  void setInt(String key, int value) {
    _values[key] = value;
  }

  void setString(String key, String value) {
    _values[key] = value;
  }

  void setStringList(String key, List<String> value) {
    _values[key] = List<String>.from(value);
  }

  void remove(String key) {
    _values.remove(key);
  }

  void clear() {
    _values.clear();
  }

  PreferencesSnapshot build() {
    return PreferencesSnapshot.fromMap(_values);
  }
}

bool arePreferenceValuesEqual(Object? left, Object? right) {
  if (left is List<String> && right is List<String>) {
    if (left.length != right.length) {
      return false;
    }

    for (var index = 0; index < left.length; index++) {
      if (left[index] != right[index]) {
        return false;
      }
    }

    return true;
  }

  return left == right;
}

Map<String, Object> _copyPreferenceValues(Map<String, Object> values) {
  return <String, Object>{
    for (final entry in values.entries)
      entry.key: _copyPreferenceValue(entry.value),
  };
}

Object _copyPreferenceValue(Object value) {
  if (value is List<String>) {
    return List<String>.unmodifiable(List<String>.from(value));
  }

  return value;
}

int _preferenceValueHash(Object value) {
  if (value is List<String>) {
    return Object.hashAll(value);
  }

  return value.hashCode;
}
