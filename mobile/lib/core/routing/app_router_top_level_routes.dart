part of 'app_router.dart';

// メインシェルの外側にあるトップレベル導線。
// タブ起点を問わず到達できる独立ページをここに集約する。
@TypedGoRoute<AuthGateRoute>(path: AppRoutePaths.authGate)
class AuthGateRoute extends GoRouteData with $AuthGateRoute {
  const AuthGateRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return const AuthGatePage();
  }
}

@TypedGoRoute<LoginRoute>(path: AppRoutePaths.login)
class LoginRoute extends GoRouteData with $LoginRoute {
  const LoginRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return const LoginPage();
  }
}

@TypedGoRoute<MatchmakingRoute>(path: AppRoutePaths.matchmaking)
class MatchmakingRoute extends GoRouteData with $MatchmakingRoute {
  const MatchmakingRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return const MatchmakingPage();
  }
}

@TypedGoRoute<GroupChatRoute>(path: '${AppRoutePaths.chat}/:groupId')
class GroupChatRoute extends GoRouteData with $GroupChatRoute {
  const GroupChatRoute({required this.groupId, this.$extra});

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

Widget _buildGroupChatPage({
  required String groupId,
  required List<String>? participantUserIds,
}) {
  return ChatPage(groupId: groupId, participantUserIds: participantUserIds);
}

@TypedGoRoute<UserProfileRoute>(path: '${AppRoutePaths.profile}/:userId')
class UserProfileRoute extends GoRouteData with $UserProfileRoute {
  const UserProfileRoute({required this.userId});

  final String userId;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return ProfilePage(userId: userId);
  }
}
