part of 'app_router.dart';

// メインシェル外で使う詳細導線（チャット・プロフィール）をまとめる。
@TypedGoRoute<GroupChatRoute>(path: '${AppRoutePaths.chat}/:groupId')
class GroupChatRoute extends GoRouteData with $GroupChatRoute {
  const GroupChatRoute({required this.groupId});

  final String groupId;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return ChatPage(groupId: groupId);
  }
}

@TypedGoRoute<UserProfileRoute>(
  path: '${AppRoutePaths.profile}/:userId',
  routes: <TypedRoute<RouteData>>[
    TypedGoRoute<ProfileEditRoute>(path: AppRoutePaths.profileEditSegment),
  ],
)
class UserProfileRoute extends GoRouteData with $UserProfileRoute {
  const UserProfileRoute({required this.userId});

  final String userId;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return ProfilePage(userId: userId, canEdit: false);
  }
}

class ProfileEditRoute extends GoRouteData with $ProfileEditRoute {
  const ProfileEditRoute({required this.userId});

  final String userId;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return const ProfileEditPage();
  }
}
