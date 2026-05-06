import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:meshica_mobile_app/core/config/app_config.dart';
import 'package:meshica_mobile_app/i18n/strings.g.dart';
import 'package:meshica_mobile_app/initialize.dart';
import 'package:meshica_mobile_app/main_app.dart';
import 'package:meshica_mobile_app/presentation/shared/auth/global_auth_failure_observer.dart';
import 'package:rive/rive.dart' as rive;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await rive.RiveNative.init();
  AppConfig.validate();
  await LocaleSettings.useDeviceLocale();

  final overrides = await initializeApp();

  runApp(
    ProviderScope(
      overrides: overrides,
      observers: [GlobalAuthFailureObserver()],
      child: TranslationProvider(child: const MainApp()),
    ),
  );
}
