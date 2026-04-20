import 'package:flutter/services.dart';
import 'package:hooks_riverpod/misc.dart';
import 'package:meshica_mobile_app/di/provider_overrides.dart';

/// アプリ起動前に必要な端末設定と DI 初期化を行います。
Future<List<Override>> initializeApp() async {
  // 画面の向きを縦固定にする
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  return createProviderOverrides();
}
