import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:meshica_mobile_app/core/config/app_config.dart';
import 'package:meshica_mobile_app/i18n/strings.g.dart';
import 'package:meshica_mobile_app/initialize.dart';
import 'package:meshica_mobile_app/main_app.dart';
import 'package:meshica_mobile_app/presentation/shared/auth/global_auth_failure_observer.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await runWithSentry(() async {
    AppConfig.validate();
    await LocaleSettings.useDeviceLocale();

    final overrides = await initializeApp();

    runApp(
      ProviderScope(
        overrides: overrides,
        observers: [GlobalAuthFailureObserver()],
        child: SentryWidget(
          child: TranslationProvider(child: const MainApp()),
        ),
      ),
    );
  });
}
