// ignore_for_file: close_sinks

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/misc.dart';
import 'package:meshica_mobile_app/core/theme/app_theme.dart';
import 'package:meshica_mobile_app/domain/model/matchmaking_status.dart';
import 'package:meshica_mobile_app/domain/model/my_buddy.dart';
import 'package:meshica_mobile_app/domain/model/overall_matching_status.dart';
import 'package:meshica_mobile_app/domain/model/user_activity_status.dart';
import 'package:meshica_mobile_app/domain/repository_interface/overall_matching_status_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/providers.dart';
import 'package:meshica_mobile_app/domain/repository_interface/user_activity_status_repository.dart';
import 'package:meshica_mobile_app/i18n/strings.g.dart';
import 'package:meshica_mobile_app/presentation/pages/home/ui/home_page.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import '../../../test_i18n.dart';

@GenerateNiceMocks([
  MockSpec<UserActivityStatusRepository>(),
  MockSpec<OverallMatchingStatusRepository>(),
])
import 'home_page_test.mocks.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('HomePage', () {
    testWidgets('初期ロード中はホーム CTA を出さずローディング表示する', (tester) async {
      final userActivityStatusRepository = MockUserActivityStatusRepository();
      final overallMatchingStatusRepository =
          MockOverallMatchingStatusRepository();
      final activityStatusController = _stubActivityStatusStream(
        userActivityStatusRepository,
      );
      when(
        overallMatchingStatusRepository.watchOverallMatchingStatus(),
      ).thenAnswer((_) => Stream.value(_overallStatus));

      await tester.pumpWidget(
        buildLocalizedTestApp(
          overrides: [
            userActivityStatusRepositoryProvider.overrideWithValue(
              userActivityStatusRepository,
            ),
            overallMatchingStatusRepositoryProvider.overrideWithValue(
              overallMatchingStatusRepository,
            ),
          ],
          child: const HomePage(),
        ),
      );
      await tester.pump();

      expect(find.text(t.home.loadingStatus), findsOneWidget);
      expect(find.text(t.home.matchStart.label), findsNothing);

      activityStatusController.add(
        const UserActivityStatus(matchmakingStatus: MatchmakingStatus.none),
      );
      await _pumpHomePage(tester);
    });

    testWidgets('通常状態では待機人数と最終更新時刻を表示する', (tester) async {
      final userActivityStatusRepository = MockUserActivityStatusRepository();
      final overallMatchingStatusRepository =
          MockOverallMatchingStatusRepository();
      final activityStatusController = _stubActivityStatusStream(
        userActivityStatusRepository,
      );
      when(
        overallMatchingStatusRepository.watchOverallMatchingStatus(),
      ).thenAnswer((_) => Stream.value(_overallStatus));

      await tester.pumpWidget(
        buildLocalizedTestApp(
          overrides: [
            userActivityStatusRepositoryProvider.overrideWithValue(
              userActivityStatusRepository,
            ),
            overallMatchingStatusRepositoryProvider.overrideWithValue(
              overallMatchingStatusRepository,
            ),
          ],
          child: const HomePage(),
        ),
      );
      activityStatusController.add(
        const UserActivityStatus(matchmakingStatus: MatchmakingStatus.none),
      );
      await _pumpHomePage(tester);

      expect(find.text(t.home.waitingCount(count: 248)), findsOneWidget);
      expect(find.textContaining('最終更新'), findsOneWidget);
      expect(find.text(t.home.redirecting), findsNothing);
    });

    testWidgets('waiting 状態では待機画面へ自動遷移する', (tester) async {
      final userActivityStatusRepository = MockUserActivityStatusRepository();
      final overallMatchingStatusRepository =
          MockOverallMatchingStatusRepository();
      final activityStatusController = _stubActivityStatusStream(
        userActivityStatusRepository,
      );
      when(
        overallMatchingStatusRepository.watchOverallMatchingStatus(),
      ).thenAnswer((_) => Stream.value(_overallStatus));

      final router = _buildHomeRouter();

      await tester.pumpWidget(
        _RouterTestApp(
          router: router,
          overrides: [
            userActivityStatusRepositoryProvider.overrideWithValue(
              userActivityStatusRepository,
            ),
            overallMatchingStatusRepositoryProvider.overrideWithValue(
              overallMatchingStatusRepository,
            ),
          ],
        ),
      );
      activityStatusController.add(
        const UserActivityStatus(matchmakingStatus: MatchmakingStatus.waiting),
      );
      await _pumpHomePage(tester);

      expect(find.text(_matchmakingPlaceholderText), findsOneWidget);
      expect(find.text(t.home.matchStart.label), findsNothing);
    });

    testWidgets('waiting 状態で /home に戻っても待機画面へ再遷移する', (
      tester,
    ) async {
      final userActivityStatusRepository = MockUserActivityStatusRepository();
      final overallMatchingStatusRepository =
          MockOverallMatchingStatusRepository();
      final activityStatusController = _stubActivityStatusStream(
        userActivityStatusRepository,
      );
      when(
        overallMatchingStatusRepository.watchOverallMatchingStatus(),
      ).thenAnswer((_) => Stream.value(_overallStatus));

      final router = _buildHomeRouter();

      await tester.pumpWidget(
        _RouterTestApp(
          router: router,
          overrides: [
            userActivityStatusRepositoryProvider.overrideWithValue(
              userActivityStatusRepository,
            ),
            overallMatchingStatusRepositoryProvider.overrideWithValue(
              overallMatchingStatusRepository,
            ),
          ],
        ),
      );
      activityStatusController.add(
        const UserActivityStatus(matchmakingStatus: MatchmakingStatus.waiting),
      );
      await _pumpHomePage(tester);
      expect(find.text(_matchmakingPlaceholderText), findsOneWidget);

      router.go('/home');
      await _pumpHomePage(tester);

      expect(find.text(_matchmakingPlaceholderText), findsOneWidget);
      expect(find.text(t.home.redirecting), findsNothing);
    });

    testWidgets('MyBuddyStatus.failed への遷移で SnackBar を表示する', (tester) async {
      final userActivityStatusRepository = MockUserActivityStatusRepository();
      final overallMatchingStatusRepository =
          MockOverallMatchingStatusRepository();
      final activityStatusController = _stubActivityStatusStream(
        userActivityStatusRepository,
      );
      when(
        overallMatchingStatusRepository.watchOverallMatchingStatus(),
      ).thenAnswer((_) => Stream.value(_overallStatus));

      await tester.pumpWidget(
        buildLocalizedTestApp(
          overrides: [
            userActivityStatusRepositoryProvider.overrideWithValue(
              userActivityStatusRepository,
            ),
            overallMatchingStatusRepositoryProvider.overrideWithValue(
              overallMatchingStatusRepository,
            ),
          ],
          child: const HomePage(),
        ),
      );
      activityStatusController.add(
        const UserActivityStatus(matchmakingStatus: MatchmakingStatus.none),
      );
      await _pumpHomePage(tester);

      expect(find.text(t.home.buddy.failed), findsNothing);

      activityStatusController.add(
        const UserActivityStatus(
          matchmakingStatus: MatchmakingStatus.none,
          myBuddy: MyBuddy.failed(),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text(t.home.buddy.failed), findsOneWidget);

      activityStatusController.add(
        const UserActivityStatus(
          matchmakingStatus: MatchmakingStatus.none,
          myBuddy: MyBuddy.failed(),
        ),
      );
      await tester.pump();

      expect(find.text(t.home.buddy.failed), findsOneWidget);
    });
  });
}

Future<void> _pumpHomePage(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}

GoRouter _buildHomeRouter() {
  return GoRouter(
    initialLocation: '/home',
    routes: [
      GoRoute(
        path: '/home',
        builder: (context, state) => const HomePage(),
      ),
      GoRoute(
        path: '/matchmaking',
        builder: (context, state) => const Scaffold(
          body: Center(child: Text(_matchmakingPlaceholderText)),
        ),
      ),
    ],
  );
}

StreamController<UserActivityStatus> _stubActivityStatusStream(
  MockUserActivityStatusRepository repository,
) {
  final controller = StreamController<UserActivityStatus>();
  when(repository.watchMyActivityStatus()).thenAnswer((_) => controller.stream);
  addTearDown(controller.close);
  return controller;
}

class _RouterTestApp extends StatelessWidget {
  const _RouterTestApp({required this.router, required this.overrides});

  final GoRouter router;
  final List<Override> overrides;

  @override
  Widget build(BuildContext context) {
    return buildLocalizedTestApp(
      overrides: overrides,
      addMaterialApp: false,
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

const _matchmakingPlaceholderText = 'Matchmaking Placeholder';

final _overallStatus = OverallMatchingStatus(
  waitingUserCount: 248,
  lastUpdatedAt: DateTime(2026, 4, 23, 12, 34),
);
