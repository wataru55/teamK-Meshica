import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:hooks_riverpod/misc.dart';
import 'package:meshica_mobile_app/core/theme/app_theme.dart';
import 'package:meshica_mobile_app/i18n/strings.g.dart';

/// i18n を使う widget test 用の共通ラッパーです。
///
/// 各 test で `TranslationProvider` / `ProviderScope` / `MaterialApp` を
/// 毎回組み立てなくて済むようにしています。
/// `context.t` を使う Widget や Material の locale 依存 UI を
/// テスト可能にするための補助であり、このファイル自体はテストケースではありません。
Widget buildLocalizedTestApp({
  required Widget child,
  List<Override> overrides = const [],
  bool addMaterialApp = true,
}) {
  LocaleSettings.setLocale(AppLocale.ja);

  final app = ProviderScope(
    overrides: overrides,
    child: addMaterialApp
        ? Builder(
            builder: (context) {
              return MaterialApp(
                theme: AppTheme.light(),
                locale: TranslationProvider.of(context).flutterLocale,
                supportedLocales: AppLocaleUtils.supportedLocales,
                localizationsDelegates: GlobalMaterialLocalizations.delegates,
                home: child,
              );
            },
          )
        : child,
  );

  return TranslationProvider(child: app);
}
