import 'dart:async';

import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:meshica_mobile_app/core/local_storage/local_storage.dart';
import 'package:meshica_mobile_app/core/local_storage/preferences.dart';
import 'package:meshica_mobile_app/data/service/local_storage/shared_preferences_storage.dart';

/// non-sensitive な preferences を stream で扱う入口です。
final preferencesDataSourceProvider = Provider<PreferencesDataSource>((ref) {
  final preferencesStorage = ref.watch(preferencesStorageProvider);
  final dataSource = PreferencesDataSourceImpl(preferencesStorage);

  ref.onDispose(dataSource.dispose);

  return dataSource;
});

/// `PreferencesStorage` を snapshot + stream ベースで扱う実装です。
final class PreferencesDataSourceImpl implements PreferencesDataSource {
  PreferencesDataSourceImpl(this._preferencesStorage);

  final PreferencesStorage _preferencesStorage;
  final StreamController<PreferencesSnapshot> _preferencesStreamController =
      StreamController<PreferencesSnapshot>.broadcast(sync: true);

  PreferencesSnapshot? _currentPreferences;
  Future<void>? _loadOperation;
  Future<void> _queuedEdit = Future<void>.value();

  @override
  Future<PreferencesSnapshot> read() async {
    await _ensureLoaded();

    return _currentPreferences!;
  }

  @override
  Stream<PreferencesSnapshot> watch() {
    return Stream<PreferencesSnapshot>.multi((controller) {
      StreamSubscription<PreferencesSnapshot>? subscription;
      var didEmitInitialValue = false;

      subscription = _preferencesStreamController.stream.listen((preferences) {
        if (!didEmitInitialValue) {
          return;
        }

        controller.add(preferences);
      }, onError: controller.addError);

      () async {
        try {
          await _ensureLoaded();
          didEmitInitialValue = true;
          controller.add(_currentPreferences!);
        } catch (error, stackTrace) {
          controller.addError(error, stackTrace);
        }
      }();

      controller.onCancel = () {
        return subscription?.cancel();
      };
    });
  }

  @override
  Future<void> edit(void Function(MutablePreferences preferences) action) {
    final operation = _queuedEdit.then((_) => _performEdit(action));
    _queuedEdit = operation.then<void>((_) {}, onError: (_, _) {});

    return operation;
  }

  void dispose() {
    unawaited(_preferencesStreamController.close());
  }

  Future<void> _ensureLoaded() async {
    if (_currentPreferences != null) {
      return;
    }

    final loadOperation = _loadOperation;
    if (loadOperation != null) {
      await loadOperation;
      return;
    }

    final nextLoadOperation = _loadCurrentPreferences();
    _loadOperation = nextLoadOperation;

    try {
      await nextLoadOperation;
    } finally {
      _loadOperation = null;
    }
  }

  Future<void> _loadCurrentPreferences() async {
    final currentValues = _preferencesStorage.readAll();
    _currentPreferences = PreferencesSnapshot.fromMap(currentValues);
  }

  Future<void> _performEdit(
    void Function(MutablePreferences preferences) action,
  ) async {
    final currentPreferences = await read();
    final mutablePreferences = MutablePreferences.from(currentPreferences);

    action(mutablePreferences);

    final nextPreferences = mutablePreferences.build();
    if (currentPreferences == nextPreferences) {
      return;
    }

    await _persistDiff(currentPreferences, nextPreferences);
    _currentPreferences = nextPreferences;
    _preferencesStreamController.add(nextPreferences);
  }

  Future<void> _persistDiff(
    PreferencesSnapshot currentPreferences,
    PreferencesSnapshot nextPreferences,
  ) async {
    final currentValues = currentPreferences.asMap();
    final nextValues = nextPreferences.asMap();

    for (final entry in nextValues.entries) {
      if (currentValues.containsKey(entry.key) &&
          arePreferenceValuesEqual(currentValues[entry.key], entry.value)) {
        continue;
      }

      await _save(entry.key, entry.value);
    }

    for (final key in currentValues.keys) {
      if (nextValues.containsKey(key)) {
        continue;
      }

      await _preferencesStorage.remove(key);
    }
  }

  Future<void> _save(String key, Object value) {
    return switch (value) {
      final bool value => _preferencesStorage.writeBool(key, value),
      final double value => _preferencesStorage.writeDouble(key, value),
      final int value => _preferencesStorage.writeInt(key, value),
      final String value => _preferencesStorage.writeString(key, value),
      final List<String> value => _preferencesStorage.writeStringList(
        key,
        List<String>.from(value),
      ),
      _ => Future<void>.error(
        StateError('Unsupported local storage value type for key: $key'),
      ),
    };
  }
}
