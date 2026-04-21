import 'package:flutter/material.dart';
import 'package:meshica_mobile_app/core/config/app_config.dart';
import 'package:meshica_mobile_app/core/config/mock_app_data.dart';
import 'package:meshica_mobile_app/core/routing/app_router.dart';
import 'package:meshica_mobile_app/presentation/components/placeholder_page_scaffold.dart';
import 'package:meshica_mobile_app/presentation/components/primary_button.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PlaceholderPageScaffold(
      title: '履歴',
      description:
          '履歴画面はまだプレースホルダーです。mock build では履歴から他ユーザーのプロフィールを開く想定の導線だけ確認できます。',
      actions: [
        if (AppConfig.isMock)
          PrimaryButton.icon(
            label: '他ユーザーのプロフィールを見る',
            icon: Icons.person_search_outlined,
            onPressed: () => const UserProfileRoute(
              userId: MockAppData.otherUserId,
            ).push<void>(context),
          ),
      ],
    );
  }
}
