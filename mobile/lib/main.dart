import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:meshica_mobile_app/core/config/app_config.dart';
import 'package:meshica_mobile_app/initialize.dart';
import 'package:meshica_mobile_app/main_app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  AppConfig.validate();

  final overrides = await initializeApp();

  runApp(ProviderScope(overrides: overrides, child: const MainApp()));
}
