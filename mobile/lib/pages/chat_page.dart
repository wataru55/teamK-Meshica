import 'package:flutter/material.dart';
import 'package:meshica_mobile_app/core/config/app_config.dart';
import 'package:meshica_mobile_app/core/config/mock_app_data.dart';
import 'package:meshica_mobile_app/core/routing/app_router.dart';
import 'package:meshica_mobile_app/presentation/components/placeholder_page_scaffold.dart';
import 'package:meshica_mobile_app/presentation/components/primary_button.dart';

class ChatPage extends StatelessWidget {
  const ChatPage({super.key, required this.groupId});

  final String groupId;

  @override
  Widget build(BuildContext context) {
    return PlaceholderPageScaffold(
      title: 'チャット',
      description: 'チャット画面はまだプレースホルダーです。現在のサンプル groupId は `$groupId` です。',
      actions: [
        if (AppConfig.isMock) ...[
          PrimaryButton.icon(
            label: '相手のプロフィールを見る',
            icon: Icons.person_outline_rounded,
            onPressed: () => const UserProfileRoute(
              userId: MockAppData.otherUserId,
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
