// ignore_for_file: close_sinks

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/misc.dart';
import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/core/routing/app_router.dart'
    show rootNavigatorKey;
import 'package:meshica_mobile_app/core/theme/app_theme.dart';
import 'package:meshica_mobile_app/domain/model/buddy_info.dart';
import 'package:meshica_mobile_app/domain/model/matchmaking_status.dart';
import 'package:meshica_mobile_app/domain/model/my_buddy.dart';
import 'package:meshica_mobile_app/domain/model/organization_model.dart';
import 'package:meshica_mobile_app/domain/model/overall_matching_status.dart';
import 'package:meshica_mobile_app/domain/model/profile.dart';
import 'package:meshica_mobile_app/domain/model/user_activity_status.dart';
import 'package:meshica_mobile_app/domain/repository_interface/overall_matching_status_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/profile_repository.dart';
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
  MockSpec<ProfileRepository>(),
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
      addTearDown(router.dispose);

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
      addTearDown(router.dispose);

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

    testWidgets('CTA 押下後の waiting 更新では待機画面を二重 push しない', (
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
      addTearDown(router.dispose);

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
        const UserActivityStatus(matchmakingStatus: MatchmakingStatus.none),
      );
      await _pumpHomePage(tester);

      await tester.tap(find.text(t.home.matchStart.label));
      await _pumpHomePage(tester);
      expect(find.text(_matchmakingPlaceholderText), findsOneWidget);

      activityStatusController.add(
        const UserActivityStatus(matchmakingStatus: MatchmakingStatus.waiting),
      );
      await _pumpHomePage(tester);
      expect(find.text(_matchmakingPlaceholderText), findsOneWidget);

      activityStatusController.add(
        const UserActivityStatus(matchmakingStatus: MatchmakingStatus.none),
      );
      await _pumpHomePage(tester);

      router.pop();
      await _pumpHomePage(tester);

      expect(find.text(_matchmakingPlaceholderText), findsNothing);
      expect(find.text(t.home.matchStart.label), findsOneWidget);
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

    testWidgets('バディ連携済み状態ではプロフィールを join して linked card を表示する', (
      tester,
    ) async {
      final userActivityStatusRepository = MockUserActivityStatusRepository();
      final overallMatchingStatusRepository =
          MockOverallMatchingStatusRepository();
      final profileRepository = MockProfileRepository();
      final activityStatusController = _stubActivityStatusStream(
        userActivityStatusRepository,
      );
      when(userActivityStatusRepository.watchMyBuddy()).thenAnswer(
        (_) => Stream.value(const MyBuddy.success(buddy: _buddyInfo)),
      );
      when(
        overallMatchingStatusRepository.watchOverallMatchingStatus(),
      ).thenAnswer((_) => Stream.value(_overallStatus));
      when(profileRepository.getUserProfile(userId: _buddyUserId)).thenAnswer(
        (_) async => _buddyProfile,
      );

      await tester.pumpWidget(
        buildLocalizedTestApp(
          overrides: [
            userActivityStatusRepositoryProvider.overrideWithValue(
              userActivityStatusRepository,
            ),
            overallMatchingStatusRepositoryProvider.overrideWithValue(
              overallMatchingStatusRepository,
            ),
            profileRepositoryProvider.overrideWithValue(profileRepository),
          ],
          child: const HomePage(),
        ),
      );
      activityStatusController.add(
        const UserActivityStatus(
          matchmakingStatus: MatchmakingStatus.none,
          myBuddy: MyBuddy.success(buddy: _buddyInfo),
        ),
      );
      await _pumpHomePage(tester);

      expect(find.text(t.home.buddy.linkedLabel), findsOneWidget);
      expect(find.text(_buddyProfile.name), findsOneWidget);
      expect(find.text(_buddyProfile.organization.name), findsOneWidget);
      expect(find.text(t.home.buddy.unlink), findsOneWidget);
      verify(profileRepository.getUserProfile(userId: _buddyUserId)).called(1);
    });

    testWidgets('プロフィール取得失敗でも linked card を維持して再読み込み CTA を表示する', (
      tester,
    ) async {
      final userActivityStatusRepository = MockUserActivityStatusRepository();
      final overallMatchingStatusRepository =
          MockOverallMatchingStatusRepository();
      final profileRepository = MockProfileRepository();
      final activityStatusController = _stubActivityStatusStream(
        userActivityStatusRepository,
      );
      when(userActivityStatusRepository.watchMyBuddy()).thenAnswer(
        (_) => Stream.value(const MyBuddy.success(buddy: _buddyInfo)),
      );
      when(
        overallMatchingStatusRepository.watchOverallMatchingStatus(),
      ).thenAnswer((_) => Stream.value(_overallStatus));
      when(profileRepository.getUserProfile(userId: _buddyUserId)).thenThrow(
        const NetworkException(message: 'profile failed'),
      );

      await tester.pumpWidget(
        buildLocalizedTestApp(
          overrides: [
            userActivityStatusRepositoryProvider.overrideWithValue(
              userActivityStatusRepository,
            ),
            overallMatchingStatusRepositoryProvider.overrideWithValue(
              overallMatchingStatusRepository,
            ),
            profileRepositoryProvider.overrideWithValue(profileRepository),
          ],
          child: const HomePage(),
        ),
      );
      activityStatusController.add(
        const UserActivityStatus(
          matchmakingStatus: MatchmakingStatus.none,
          myBuddy: MyBuddy.success(buddy: _buddyInfo),
        ),
      );
      await _pumpHomePage(tester);

      expect(find.text(t.home.buddy.linkedLabel), findsOneWidget);
      expect(find.text(t.home.buddy.profileLoadFailed), findsOneWidget);
      expect(find.text(t.home.buddy.profileRetry), findsOneWidget);
      expect(find.text(t.home.buddy.unlink), findsOneWidget);
    });

    testWidgets('buddy contract error は page-level error にせずカード近傍に表示する', (
      tester,
    ) async {
      final userActivityStatusRepository = MockUserActivityStatusRepository();
      final overallMatchingStatusRepository =
          MockOverallMatchingStatusRepository();
      final activityStatusController = _stubActivityStatusStream(
        userActivityStatusRepository,
      );
      final buddyController = _stubBuddyStream(userActivityStatusRepository);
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

      buddyController.addError(
        const ValidationException(message: 'invalid buddy contract'),
      );
      await tester.pump();

      expect(find.text(t.home.matchStart.label), findsOneWidget);
      expect(find.text(t.home.buddy.contractError), findsOneWidget);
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
    navigatorKey: rootNavigatorKey,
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

StreamController<MyBuddy> _stubBuddyStream(
  MockUserActivityStatusRepository repository,
) {
  final controller = StreamController<MyBuddy>();
  when(repository.watchMyBuddy()).thenAnswer((_) => controller.stream);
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

const _buddyUserId = 'buddy-user-1';

const _buddyInfo = BuddyInfo(
  buddyId: 'buddy-relationship-1',
  buddyUserId: _buddyUserId,
);

const _buddyProfile = Profile(
  userId: _buddyUserId,
  name: '佐藤 花子',
  organization: OrganizationModel(id: 'org-1', name: 'Creative Center'),
  isLoginUser: false,
);
