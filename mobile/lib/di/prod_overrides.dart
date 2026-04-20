import 'package:hooks_riverpod/misc.dart';
import 'package:meshica_mobile_app/data/service/local_storage/shared_preferences_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 本番起動時の依存実装を Provider override として組み立てます。
Future<List<Override>> createProdOverrides() async {
  final sharedPreferences = await SharedPreferences.getInstance();

  return [sharedPreferencesProvider.overrideWithValue(sharedPreferences)];
}
