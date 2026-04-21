import 'package:flutter/material.dart';
import 'package:meshica_mobile_app/core/config/app_config.dart';
import 'package:meshica_mobile_app/core/config/mock_app_data.dart';
import 'package:meshica_mobile_app/core/routing/app_router.dart';
import 'package:meshica_mobile_app/presentation/components/placeholder_page_scaffold.dart';
import 'package:meshica_mobile_app/presentation/components/primary_button.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return PlaceholderPageScaffold(
      title: 'ホーム',
      description: 'ホーム画面はまだプレースホルダーです。mock build ではマッチング画面やサンプルチャットへ進めます。',
      actions: [
        if (AppConfig.isMock) ...[
          PrimaryButton.icon(
            label: 'マッチング画面へ',
            icon: Icons.lunch_dining_outlined,
            onPressed: () => const MatchmakingRoute().push<void>(context),
          ),
          PrimaryButton.icon(
            label: 'サンプルチャットへ',
            icon: Icons.forum_outlined,
            onPressed: () => const GroupChatRoute(
              groupId: MockAppData.sampleGroupId,
            ).push<void>(context),
          ),
        ],
      ],
    );
  }
}
