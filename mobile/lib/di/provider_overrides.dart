import 'package:hooks_riverpod/misc.dart';
import 'package:meshica_mobile_app/di/prod_overrides.dart';

/// 現在のビルドで利用する Provider override 一覧を返します。
Future<List<Override>> createProviderOverrides() {
  return createProdOverrides();
}
