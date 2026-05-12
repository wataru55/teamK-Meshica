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
import 'package:meshica_mobile_app/domain/model/device_location_permission_status.dart';
import 'package:meshica_mobile_app/domain/model/matchmaking_status.dart';
import 'package:meshica_mobile_app/domain/model/my_buddy.dart';
import 'package:meshica_mobile_app/domain/model/organization_model.dart';
import 'package:meshica_mobile_app/domain/model/overall_matching_status.dart';
import 'package:meshica_mobile_app/domain/model/profile.dart';
import 'package:meshica_mobile_app/domain/model/user_activity_status.dart';
import 'package:meshica_mobile_app/domain/repository_interface/device_location_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/overall_matching_status_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/profile_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/providers.dart';
import 'package:meshica_mobile_app/domain/repository_interface/user_activity_status_repository.dart';
import 'package:meshica_mobile_app/i18n/strings.g.dart';
import 'package:meshica_mobile_app/presentation/components/main_tab_scaffold.dart';
import 'package:meshica_mobile_app/presentation/pages/home/ui/home_page.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import '../../../test_i18n.dart';

@GenerateNiceMocks([
  MockSpec<UserActivityStatusRepository>(),
  MockSpec<OverallMatchingStatusRepository>(),
  MockSpec<ProfileRepository>(),
  MockSpec<DeviceLocationRepository>(),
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
      final deviceLocationRepository = MockDeviceLocationRepository();
      final activityStatusController = _stubActivityStatusStream(
        userActivityStatusRepository,
      );
      when(
        overallMatchingStatusRepository.watchOverallMatchingStatus(),
      ).thenAnswer((_) => Stream.value(_overallStatus));
      when(deviceLocationRepository.checkDeviceLocationPermission()).thenAnswer(
        (_) async => DeviceLocationPermissionStatus.whileInUse,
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

    testWidgets('マスコット吹き出しを初回表示後3秒で消し10秒周期で再表示する', (
      tester,
    ) async {
      final userActivityStatusRepository = MockUserActivityStatusRepository();
      final overallMatchingStatusRepository =
          MockOverallMatchingStatusRepository();
      final deviceLocationRepository = MockDeviceLocationRepository();
      final activityStatusController = _stubActivityStatusStream(
        userActivityStatusRepository,
      );
      when(
        overallMatchingStatusRepository.watchOverallMatchingStatus(),
      ).thenAnswer((_) => Stream.value(_overallStatus));
      when(deviceLocationRepository.checkDeviceLocationPermission()).thenAnswer(
        (_) async => DeviceLocationPermissionStatus.whileInUse,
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
          ],
          child: const HomePage(),
        ),
      );
      activityStatusController.add(
        const UserActivityStatus(matchmakingStatus: MatchmakingStatus.none),
      );
      await _pumpHomePage(tester);

      final speechBubbleFinder = find.byKey(
        const ValueKey<String>('home.matchStart.speechBubble'),
      );
      final speechMessages = t.home.matchStart.speeches;

      expect(speechMessages, orderedEquals(_expectedMatchStartSpeeches));
      expect(speechMessages, isNot(contains('ちょっと話そ')));

      expect(speechBubbleFinder, findsOneWidget);
      expect(_findSpeechMessage(speechMessages), findsOneWidget);

      final firstSpeechMessage = _visibleSpeechMessage(tester, speechMessages);

      await tester.pump(const Duration(seconds: 3));

      expect(speechBubbleFinder, findsNothing);
      expect(_findSpeechMessage(speechMessages), findsNothing);

      await tester.pump(const Duration(seconds: 7));

      expect(speechBubbleFinder, findsOneWidget);
      expect(_findSpeechMessage(speechMessages), findsOneWidget);
      expect(
        _visibleSpeechMessage(tester, speechMessages),
        isNot(firstSpeechMessage),
      );
    });

    testWidgets('iPhone 8 相当ではスクロールせず CTA サイズとバディカードを維持する', (
      tester,
    ) async {
      _configureSurfaceSize(tester, size: const Size(375, 667));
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
          child: const _HomePageWithBottomNavigation(),
        ),
      );
      activityStatusController.add(
        const UserActivityStatus(matchmakingStatus: MatchmakingStatus.none),
      );
      await _pumpHomePage(tester);

      expect(tester.takeException(), isNull);
      expect(find.byType(Scrollable), findsNothing);
      expect(find.byType(SingleChildScrollView), findsNothing);
      expect(find.text(t.home.matchStart.label), findsOneWidget);
      expect(find.text(t.home.buddy.title), findsOneWidget);
      expect(find.text(t.home.buddy.inviteCode.showButton), findsOneWidget);

      final ctaSize = tester.getSize(
        find.byKey(const ValueKey<String>('home.matchStart.buttonFace')),
      );
      final statusBottom = tester.getBottomLeft(find.textContaining('最終更新')).dy;
      final ctaTop = tester
          .getTopLeft(find.byKey(const ValueKey<String>('home.matchStart.cta')))
          .dy;
      final ctaBottom = tester
          .getBottomLeft(
            find.byKey(const ValueKey<String>('home.matchStart.cta')),
          )
          .dy;
      final buddyTop = tester
          .getTopLeft(find.byKey(const ValueKey<String>('home.buddy.card')))
          .dy;
      expect(ctaSize.width, greaterThanOrEqualTo(216));
      expect(ctaSize.height, greaterThanOrEqualTo(216));
      expect(ctaSize.width, closeTo(216, 0.01));
      expect(ctaTop, closeTo(statusBottom, 0.01));
      expect(buddyTop, closeTo(ctaBottom, 0.01));
    });

    testWidgets('iPhone 16 Plus 相当では外側余白よりコンポーネント間を広く取る', (
      tester,
    ) async {
      _configureSurfaceSize(tester, size: const Size(430, 932));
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
          child: const _HomePageWithBottomNavigation(),
        ),
      );
      activityStatusController.add(
        const UserActivityStatus(matchmakingStatus: MatchmakingStatus.none),
      );
      await _pumpHomePage(tester);

      expect(tester.takeException(), isNull);

      final contentTop = tester
          .getTopLeft(find.byKey(const ValueKey<String>('home.hero.badge')))
          .dy;
      final contentBottom = tester
          .getBottomLeft(find.byKey(const ValueKey<String>('home.buddy.card')))
          .dy;
      final contentCenter = (contentTop + contentBottom) / 2;
      final bodyBottom = tester
          .getTopLeft(
            find.byKey(const ValueKey<String>('mainTab.navigationBar')),
          )
          .dy;
      final bodyCenter = bodyBottom / 2;
      final outerTopGap = contentTop;
      final outerBottomGap = bodyBottom - contentBottom;
      final statusBottom = tester.getBottomLeft(find.textContaining('最終更新')).dy;
      final ctaFinder = find.byKey(
        const ValueKey<String>('home.matchStart.cta'),
      );
      final ctaButtonFinder = find.byKey(
        const ValueKey<String>('home.matchStart.buttonFace'),
      );
      final ctaTop = tester.getTopLeft(ctaFinder).dy;
      final ctaBottom = tester.getBottomLeft(ctaFinder).dy;
      final ctaSize = tester.getSize(ctaButtonFinder);
      final ctaButtonSideGap = (382 - ctaSize.width) / 2;
      final ctaCanvasSize = tester.getSize(
        find.byKey(const ValueKey<String>('home.matchStart.canvas')),
      );
      final buddyTop = tester
          .getTopLeft(find.byKey(const ValueKey<String>('home.buddy.card')))
          .dy;
      final heroToCtaGap = ctaTop - statusBottom;
      final ctaToBuddyGap = buddyTop - ctaBottom;

      expect(contentCenter, closeTo(bodyCenter, 24));
      expect(ctaSize.width, greaterThanOrEqualTo(264));
      expect(ctaButtonSideGap, greaterThan((327 - 216) / 2));
      expect(ctaButtonSideGap, lessThan(60));
      expect(heroToCtaGap, greaterThan(48));
      expect(ctaToBuddyGap, greaterThan(48));
      expect(heroToCtaGap, greaterThan(outerTopGap));
      expect(ctaToBuddyGap, greaterThan(outerBottomGap));
      expect(ctaCanvasSize.width, closeTo(ctaSize.width, 0.01));
      expect(ctaCanvasSize.height, closeTo(ctaSize.height, 0.01));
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
      final deviceLocationRepository = MockDeviceLocationRepository();
      final activityStatusController = _stubActivityStatusStream(
        userActivityStatusRepository,
      );
      when(
        overallMatchingStatusRepository.watchOverallMatchingStatus(),
      ).thenAnswer((_) => Stream.value(_overallStatus));
      when(deviceLocationRepository.checkDeviceLocationPermission()).thenAnswer(
        (_) async => DeviceLocationPermissionStatus.whileInUse,
      );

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
            deviceLocationRepositoryProvider.overrideWithValue(
              deviceLocationRepository,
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

    testWidgets('CTA 押下時は permission request 完了後に待機画面へ遷移する', (
      tester,
    ) async {
      final userActivityStatusRepository = MockUserActivityStatusRepository();
      final overallMatchingStatusRepository =
          MockOverallMatchingStatusRepository();
      final deviceLocationRepository = MockDeviceLocationRepository();
      final activityStatusController = _stubActivityStatusStream(
        userActivityStatusRepository,
      );
      final requestCompleter = Completer<DeviceLocationPermissionStatus>();
      when(
        overallMatchingStatusRepository.watchOverallMatchingStatus(),
      ).thenAnswer((_) => Stream.value(_overallStatus));
      when(deviceLocationRepository.checkDeviceLocationPermission()).thenAnswer(
        (_) async => DeviceLocationPermissionStatus.denied,
      );
      when(
        deviceLocationRepository.requestDeviceLocationPermission(),
      ).thenAnswer((_) => requestCompleter.future);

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
            deviceLocationRepositoryProvider.overrideWithValue(
              deviceLocationRepository,
            ),
          ],
        ),
      );
      activityStatusController.add(
        const UserActivityStatus(matchmakingStatus: MatchmakingStatus.none),
      );
      await _pumpHomePage(tester);

      await tester.tap(find.text(t.home.matchStart.label));
      await tester.pump();

      expect(find.text(_matchmakingPlaceholderText), findsNothing);
      verify(
        deviceLocationRepository.checkDeviceLocationPermission(),
      ).called(1);
      verify(
        deviceLocationRepository.requestDeviceLocationPermission(),
      ).called(1);

      requestCompleter.complete(DeviceLocationPermissionStatus.whileInUse);
      await _pumpHomePage(tester);

      expect(find.text(_matchmakingPlaceholderText), findsOneWidget);
      verifyNever(deviceLocationRepository.fetchCurrentDeviceLocation());
    });

    testWidgets('CTA 押下時の permission 拒否では待機画面へ遷移しない', (tester) async {
      final userActivityStatusRepository = MockUserActivityStatusRepository();
      final overallMatchingStatusRepository =
          MockOverallMatchingStatusRepository();
      final deviceLocationRepository = MockDeviceLocationRepository();
      final activityStatusController = _stubActivityStatusStream(
        userActivityStatusRepository,
      );
      when(
        overallMatchingStatusRepository.watchOverallMatchingStatus(),
      ).thenAnswer((_) => Stream.value(_overallStatus));
      when(deviceLocationRepository.checkDeviceLocationPermission()).thenAnswer(
        (_) async => DeviceLocationPermissionStatus.deniedForever,
      );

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
            deviceLocationRepositoryProvider.overrideWithValue(
              deviceLocationRepository,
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

      expect(find.text(_matchmakingPlaceholderText), findsNothing);
      expect(
        find.text(t.matchmaking.error.locationPermissionDescription),
        findsOneWidget,
      );
      verifyNever(deviceLocationRepository.requestDeviceLocationPermission());
      verifyNever(deviceLocationRepository.fetchCurrentDeviceLocation());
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

void _configureSurfaceSize(WidgetTester tester, {required Size size}) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
}

Finder _findSpeechMessage(List<String> speechMessages) {
  return find.byWidgetPredicate(
    (widget) => widget is Text && speechMessages.contains(widget.data),
  );
}

String _visibleSpeechMessage(
  WidgetTester tester,
  List<String> speechMessages,
) {
  final speechText = tester.widget<Text>(_findSpeechMessage(speechMessages));
  return speechText.data!;
}

class _HomePageWithBottomNavigation extends StatelessWidget {
  const _HomePageWithBottomNavigation();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: const HomePage(),
      bottomNavigationBar: MainTabNavigationBar(
        currentIndex: 1,
        onTap: (_) {},
      ),
    );
  }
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

const _expectedMatchStartSpeeches = [
  'おはよー',
  'おなかすいたね',
  'ランチ仲間さがそ',
  '今日はなに食べる？',
  'いいお店あるかな',
];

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
