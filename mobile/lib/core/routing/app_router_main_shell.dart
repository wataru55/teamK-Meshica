part of 'app_router.dart';

// メインタブのシェル構成。
// 3つのブランチ（履歴・ホーム・プロフィール）をまとめて管理する。
@TypedStatefulShellRoute<MainShellRouteData>(
  branches: <TypedStatefulShellBranch<StatefulShellBranchData>>[
    TypedStatefulShellBranch<HistoryTabBranchData>(
      routes: <TypedRoute<RouteData>>[
        TypedGoRoute<HistoryTabRoute>(path: AppRoutePaths.history),
      ],
    ),
    TypedStatefulShellBranch<HomeTabBranchData>(
      routes: <TypedRoute<RouteData>>[
        TypedGoRoute<HomeTabRoute>(
          path: AppRoutePaths.home,
          routes: <TypedRoute<RouteData>>[
            TypedGoRoute<MatchmakingRoute>(
              path: AppRoutePaths.matchmakingSegment,
            ),
            TypedGoRoute<HomeGroupChatRoute>(
              path: '${AppRoutePaths.homeChatSegment}/:groupId',
            ),
          ],
        ),
      ],
    ),
    TypedStatefulShellBranch<ProfileTabBranchData>(
      routes: <TypedRoute<RouteData>>[
        TypedGoRoute<ProfileTabRoute>(
          path: AppRoutePaths.profile,
          routes: <TypedRoute<RouteData>>[
            TypedGoRoute<ProfileEditRoute>(
              path: AppRoutePaths.profileEditSegment,
            ),
          ],
        ),
      ],
    ),
  ],
)
class MainShellRouteData extends StatefulShellRouteData {
  const MainShellRouteData();

  @override
  Widget builder(
    BuildContext context,
    GoRouterState state,
    StatefulNavigationShell navigationShell,
  ) {
    return MainTabScaffold(
      navigationShell: navigationShell,
      showBottomNavigationBar: !_hidesBottomNavigationBar(state.uri.path),
      onProfileTabLongPress: AppConfig.isProduction
          ? null
          : () => showDeveloperScreenModal(context),
    );
  }

  bool _hidesBottomNavigationBar(String path) {
    return path == AppRoutePaths.matchmaking ||
        path.startsWith('${AppRoutePaths.homeChat}/');
  }
}

// ブランチ識別用のデータクラス。
class HistoryTabBranchData extends StatefulShellBranchData {
  const HistoryTabBranchData();
}

class HomeTabBranchData extends StatefulShellBranchData {
  const HomeTabBranchData();
}

class ProfileTabBranchData extends StatefulShellBranchData {
  const ProfileTabBranchData();
}
