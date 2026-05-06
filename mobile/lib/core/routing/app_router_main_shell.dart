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
        TypedGoRoute<HomeTabRoute>(path: AppRoutePaths.home),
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

  static Widget $navigatorContainerBuilder(
    BuildContext context,
    StatefulNavigationShell navigationShell,
    List<Widget> children,
  ) {
    return _MainTabSwipeContainer(
      navigationShell: navigationShell,
      children: children,
    );
  }

  @override
  Widget builder(
    BuildContext context,
    GoRouterState state,
    StatefulNavigationShell navigationShell,
  ) {
    return MessageEventsLifecycle(
      child: MainTabScaffold(
        navigationShell: navigationShell,
        onProfileTabLongPress: AppConfig.canShowDeveloperScreen
            ? () => showDeveloperScreenModal(context)
            : null,
      ),
    );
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

class _MainTabSwipeContainer extends StatefulWidget {
  const _MainTabSwipeContainer({
    required this.navigationShell,
    required this.children,
  });

  final StatefulNavigationShell navigationShell;
  final List<Widget> children;

  @override
  State<_MainTabSwipeContainer> createState() => _MainTabSwipeContainerState();
}

class _MainTabSwipeContainerState extends State<_MainTabSwipeContainer> {
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(
      initialPage: widget.navigationShell.currentIndex,
    );
  }

  @override
  void didUpdateWidget(covariant _MainTabSwipeContainer oldWidget) {
    super.didUpdateWidget(oldWidget);
    final currentIndex = widget.navigationShell.currentIndex;
    if (oldWidget.navigationShell.currentIndex == currentIndex ||
        !_pageController.hasClients) {
      return;
    }

    final page = _pageController.page;
    if (page != null && page.round() == currentIndex) {
      return;
    }

    _pageController.animateToPage(
      currentIndex,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PageView(
      key: const ValueKey<String>('mainTab.swipeContainer'),
      controller: _pageController,
      physics: _canSwipe(context)
          ? const PageScrollPhysics()
          : const NeverScrollableScrollPhysics(),
      onPageChanged: (index) {
        if (index == widget.navigationShell.currentIndex) {
          return;
        }
        widget.navigationShell.goBranch(index);
      },
      children: [
        for (final child in widget.children)
          _MainTabKeepAlivePage(child: child),
      ],
    );
  }

  bool _canSwipe(BuildContext context) {
    final path = GoRouterState.of(context).uri.path;
    return switch (path) {
      AppRoutePaths.history ||
      AppRoutePaths.home ||
      AppRoutePaths.profile => true,
      _ => false,
    };
  }
}

class _MainTabKeepAlivePage extends StatefulWidget {
  const _MainTabKeepAlivePage({required this.child});

  final Widget child;

  @override
  State<_MainTabKeepAlivePage> createState() => _MainTabKeepAlivePageState();
}

class _MainTabKeepAlivePageState extends State<_MainTabKeepAlivePage>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}
