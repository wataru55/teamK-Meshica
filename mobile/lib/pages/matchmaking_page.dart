import 'package:flutter/material.dart';
import 'package:meshica_mobile_app/core/config/app_config.dart';
import 'package:meshica_mobile_app/core/config/mock_app_data.dart';
import 'package:meshica_mobile_app/core/routing/app_router.dart';
import 'package:meshica_mobile_app/presentation/components/placeholder_page_scaffold.dart';
import 'package:meshica_mobile_app/presentation/components/primary_button.dart';

class MatchmakingPage extends StatelessWidget {
  const MatchmakingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PlaceholderPageScaffold(
      title: 'マッチング',
      description:
          'マッチング画面はまだプレースホルダーです。mock build ではマッチ成立後の遷移先としてサンプルチャットを開けます。',
      actions: [
        if (AppConfig.isMock) ...[
          PrimaryButton.icon(
            label: 'サンプルチャットを開く',
            icon: Icons.chat_bubble_outline_rounded,
            onPressed: () => const GroupChatRoute(
              groupId: MockAppData.sampleGroupId,
            ).push<void>(context),
          ),
          PrimaryButton.icon(
            label: 'ホームへ戻る',
            icon: Icons.home_rounded,
            onPressed: () => const HomeTabRoute().go(context),
          ),
        ],
      ],
    );
  }
}
