import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/data/service/local_storage/preferences_data_source.dart';
import 'package:meshica_mobile_app/data/service/local_storage/shared_preferences_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('read loads current preferences snapshot', () async {
    final harness = await _createHarness({
      'is_enabled': true,
      'retry_count': 2,
      'labels': <String>['a', 'b'],
    });
    addTearDown(harness.dataSource.dispose);

    final snapshot = await harness.dataSource.read();

    expect(snapshot.getBool('is_enabled'), isTrue);
    expect(snapshot.getInt('retry_count'), 2);
    expect(snapshot.getStringList('labels'), <String>['a', 'b']);
  });

  test('watch emits initial snapshot and later edits', () async {
    final harness = await _createHarness({'is_enabled': true});
    addTearDown(harness.dataSource.dispose);

    final emittedValues = <bool?>[];
    final subscription = harness.dataSource
        .watch()
        .map((snapshot) => snapshot.getBool('is_enabled'))
        .listen(emittedValues.add);
    addTearDown(subscription.cancel);

    await Future<void>.delayed(Duration.zero);
    expect(emittedValues, <bool?>[true]);

    await harness.dataSource.edit((preferences) {
      preferences.setBool('is_enabled', false);
    });

    await Future<void>.delayed(Duration.zero);
    expect(emittedValues, <bool?>[true, false]);
  });

  test('edit persists saves and removals as a diff', () async {
    final harness = await _createHarness({
      'stale': 'legacy',
      'user_name': 'before',
    });
    addTearDown(harness.dataSource.dispose);

    await harness.dataSource.edit((preferences) {
      preferences.remove('stale');
      preferences.setString('user_name', 'after');
      preferences.setInt('launch_count', 3);
    });

    expect(harness.storage.readAll(), <String, Object>{
      'user_name': 'after',
      'launch_count': 3,
    });
  });

  test('edit operations are applied sequentially', () async {
    final harness = await _createHarness({'count': 1});
    addTearDown(harness.dataSource.dispose);

    await Future.wait(<Future<void>>[
      harness.dataSource.edit((preferences) {
        preferences.setInt('count', (preferences.getInt('count') ?? 0) + 1);
      }),
      harness.dataSource.edit((preferences) {
        preferences.setInt('count', (preferences.getInt('count') ?? 0) + 1);
      }),
    ]);

    final snapshot = await harness.dataSource.read();
    expect(snapshot.getInt('count'), 3);
  });
}

Future<_Harness> _createHarness(Map<String, Object> initialValues) async {
  SharedPreferences.setMockInitialValues(initialValues);
  final sharedPreferences = await SharedPreferences.getInstance();
  final storage = SharedPreferencesStorage(sharedPreferences);
  final dataSource = PreferencesDataSourceImpl(storage);

  return _Harness(storage: storage, dataSource: dataSource);
}

final class _Harness {
  const _Harness({required this.storage, required this.dataSource});

  final SharedPreferencesStorage storage;
  final PreferencesDataSourceImpl dataSource;
}
