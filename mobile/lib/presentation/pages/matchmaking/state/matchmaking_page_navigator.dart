import 'dart:async';

import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:meshica_mobile_app/core/routing/app_router.dart';

/// `MatchmakingPage` から発火する画面遷移を抽象化します。
abstract interface class MatchmakingPageNavigator {
  /// ホームタブへ戻ります。
  void goHome();

  /// マッチ成立済みパーティのグループチャットを開きます。
  void openGroupChat({required String partyId});
}

/// `MatchmakingPage` 用の navigator 実装を注入する provider です。
final matchmakingPageNavigatorProvider = Provider<MatchmakingPageNavigator>(
  (_) => const GoRouterMatchmakingPageNavigator(),
);

/// `GoRouter` ベースで `MatchmakingPage` の導線を解決する実装です。
final class GoRouterMatchmakingPageNavigator
    implements MatchmakingPageNavigator {
  const GoRouterMatchmakingPageNavigator();

  @override
  void goHome() {
    appRouter.go(const HomeTabRoute().location);
  }

  @override
  void openGroupChat({required String partyId}) {
    unawaited(
      appRouter.pushReplacement<void>(
        GroupChatRoute(groupId: partyId).location,
      ),
    );
  }
}
