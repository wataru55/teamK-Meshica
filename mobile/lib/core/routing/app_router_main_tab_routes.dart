part of 'app_router.dart';

// メインタブ配下で表示する実ルート群。
// シェル/ブランチ定義とは分離して、画面ルートだけをここに集約する。
class HistoryTabRoute extends GoRouteData with $HistoryTabRoute {
  const HistoryTabRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return const HistoryPage();
  }
}

class HomeTabRoute extends GoRouteData with $HomeTabRoute {
  const HomeTabRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return const HomePage();
  }
}

class ProfileTabRoute extends GoRouteData with $ProfileTabRoute {
  const ProfileTabRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return const ProfilePage();
  }
}

class ProfileEditRoute extends GoRouteData with $ProfileEditRoute {
  const ProfileEditRoute({required this.$extra});

  final Profile $extra;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return ProfileEditPage(initialProfile: $extra);
  }
}

// ホーム配下の詳細導線。
class MatchmakingRoute extends GoRouteData with $MatchmakingRoute {
  const MatchmakingRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return const MatchmakingPage();
  }
}

class HomeGroupChatRoute extends GoRouteData with $HomeGroupChatRoute {
  const HomeGroupChatRoute({required this.groupId, this.$extra});

  final String groupId;
  final List<String>? $extra;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return _buildGroupChatPage(
      groupId: groupId,
      participantUserIds: $extra,
    );
  }
}
