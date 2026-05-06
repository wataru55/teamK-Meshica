import 'package:flutter/services.dart';
import 'package:hooks_riverpod/misc.dart';
import 'package:meshica_mobile_app/core/config/app_config.dart';
import 'package:meshica_mobile_app/di/provider_overrides.dart';
import 'package:rive/rive.dart' as rive;
import 'package:sentry_flutter/sentry_flutter.dart';

/// Sentry を有効にする場合は `--dart-define-from-file=...` で `SENTRY_DSN` を渡す。
Future<void> runWithSentry(Future<void> Function() appRunner) async {
  if (AppConfig.sentryEnabled) {
    await SentryFlutter.init(
      (options) {
        options.dsn = AppConfig.sentryDsn;
        options.environment = AppConfig.appMode;
        options.sendDefaultPii = true;
        options.tracesSampleRate = 1.0;
        options.replay.sessionSampleRate = 0.1;
        options.replay.onErrorSampleRate = 1.0;
      },
      appRunner: appRunner,
    );
  } else {
    await appRunner();
  }
}

/// アプリ起動前に必要な端末設定と DI 初期化を行います。
Future<List<Override>> initializeApp() async {
  await rive.RiveNative.init();

  // 画面の向きを縦固定にする
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  return createProviderOverrides();
}
