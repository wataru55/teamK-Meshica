import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/misc.dart';
import 'package:meshica_mobile_app/core/routing/app_route_paths.dart';
import 'package:meshica_mobile_app/core/routing/app_router.dart';
import 'package:meshica_mobile_app/core/theme/app_theme.dart';
import 'package:meshica_mobile_app/domain/model/matchmaking_status.dart';
import 'package:meshica_mobile_app/domain/model/overall_matching_status.dart';
import 'package:meshica_mobile_app/domain/model/user_activity_status.dart';
import 'package:meshica_mobile_app/domain/repository_interface/overall_matching_status_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/providers.dart';
import 'package:meshica_mobile_app/domain/repository_interface/user_activity_status_repository.dart';
import 'package:meshica_mobile_app/i18n/strings.g.dart';
import 'package:meshica_mobile_app/presentation/pages/matchmaking/state/matchmaking_page_controller.dart';
import 'package:meshica_mobile_app/presentation/pages/matchmaking/state/matchmaking_page_navigator.dart';
import 'package:meshica_mobile_app/presentation/pages/matchmaking/state/matchmaking_page_state.dart';

import '../../test_i18n.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('正常系', () {
    testWidgets('ホームでは下タブを表示する', (tester) async {
      final router = GoRouter(
        initialLocation: AppRoutePaths.home,
        routes: $appRoutes,
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        _RouterTestApp(router: router, overrides: _homeOverrides),
      );
      await _pumpRoute(tester);

      expect(find.byType(BottomNavigationBar), findsOneWidget);
      expect(find.text(t.tabs.home), findsOneWidget);
    });

    testWidgets('マッチング画面では下タブを表示しない', (tester) async {
      final router = GoRouter(
        initialLocation: AppRoutePaths.matchmaking,
        routes: $appRoutes,
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        _RouterTestApp(
          router: router,
          overrides: [
            ..._homeOverrides,
            matchmakingPageControllerProvider.overrideWithValue(
              const MatchmakingPageState(
                phase: MatchmakingPhase.searching,
                currentUserId: 'user-1',
              ),
            ),
            matchmakingPageNavigatorProvider.overrideWithValue(
              const _NoopMatchmakingPageNavigator(),
            ),
          ],
        ),
      );
      await _pumpRoute(tester);

      expect(find.byType(BottomNavigationBar), findsNothing);
      expect(find.text(t.tabs.home), findsNothing);
      expect(find.text(t.matchmaking.searching.semantics), findsOneWidget);
    });
  });
}

class _RouterTestApp extends StatelessWidget {
  const _RouterTestApp({required this.router, required this.overrides});

  final GoRouter router;
  final List<Override> overrides;

  @override
  Widget build(BuildContext context) {
    return buildLocalizedTestApp(
      addMaterialApp: false,
      overrides: overrides,
      child: Builder(
        builder: (context) {
          return MaterialApp.router(
            theme: AppTheme.light(),
            locale: TranslationProvider.of(context).flutterLocale,
            supportedLocales: AppLocaleUtils.supportedLocales,
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            routerConfig: router,
          );
        },
      ),
    );
  }
}

final _homeOverrides = <Override>[
  userActivityStatusRepositoryProvider.overrideWithValue(
    const _FakeUserActivityStatusRepository(),
  ),
  overallMatchingStatusRepositoryProvider.overrideWithValue(
    const _FakeOverallMatchingStatusRepository(),
  ),
];

final class _FakeUserActivityStatusRepository
    implements UserActivityStatusRepository {
  const _FakeUserActivityStatusRepository();

  @override
  Future<UserActivityStatus> getMyActivityStatus() async {
    return const UserActivityStatus(matchmakingStatus: MatchmakingStatus.none);
  }
}

final class _FakeOverallMatchingStatusRepository
    implements OverallMatchingStatusRepository {
  const _FakeOverallMatchingStatusRepository();

  @override
  Stream<OverallMatchingStatus> watchOverallMatchingStatus() {
    return Stream.value(
      OverallMatchingStatus(
        waitingUserCount: 0,
        lastUpdatedAt: DateTime(2026, 4, 29, 12),
      ),
    );
  }
}

final class _NoopMatchmakingPageNavigator implements MatchmakingPageNavigator {
  const _NoopMatchmakingPageNavigator();

  @override
  void goHome() {}

  @override
  void openGroupChat({required String partyId}) {}
}

Future<void> _pumpRoute(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pump();
}
