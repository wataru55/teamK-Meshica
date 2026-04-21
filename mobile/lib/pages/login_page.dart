import 'package:flutter/material.dart';
import 'package:meshica_mobile_app/core/config/app_config.dart';
import 'package:meshica_mobile_app/core/routing/app_router.dart';
import 'package:meshica_mobile_app/presentation/components/placeholder_page_scaffold.dart';
import 'package:meshica_mobile_app/presentation/components/primary_button.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PlaceholderPageScaffold(
      title: 'ログイン',
      description:
          'ログイン画面はまだプレースホルダーです。mock build ではこの画面から bottom navigation 付きの shell route へ入れます。',
      actions: [
        if (AppConfig.isMock)
          PrimaryButton.icon(
            label: 'モックでログイン',
            icon: Icons.login_rounded,
            onPressed: () => const HomeTabRoute().go(context),
          ),
      ],
    );
  }
}
