import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/misc.dart';
import 'package:meshica_mobile_app/core/routing/app_route_paths.dart';
import 'package:meshica_mobile_app/core/routing/app_router.dart';
import 'package:meshica_mobile_app/core/theme/app_theme.dart';
import 'package:meshica_mobile_app/domain/model/chat_message.dart';
import 'package:meshica_mobile_app/domain/model/chat_participant.dart';
import 'package:meshica_mobile_app/domain/model/history_summary.dart';
import 'package:meshica_mobile_app/domain/model/matchmaking_status.dart';
import 'package:meshica_mobile_app/domain/model/my_buddy.dart';
import 'package:meshica_mobile_app/domain/model/organization_model.dart';
import 'package:meshica_mobile_app/domain/model/overall_matching_status.dart';
import 'package:meshica_mobile_app/domain/model/profile.dart';
import 'package:meshica_mobile_app/domain/model/user_activity_status.dart';
import 'package:meshica_mobile_app/domain/repository_interface/chat_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/history_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/overall_matching_status_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/profile_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/providers.dart';
import 'package:meshica_mobile_app/domain/repository_interface/user_activity_status_repository.dart';
import 'package:meshica_mobile_app/i18n/strings.g.dart';
import 'package:meshica_mobile_app/presentation/components/main_tab_scaffold.dart';
import 'package:meshica_mobile_app/presentation/pages/matchmaking/state/matchmaking_page_controller.dart';
import 'package:meshica_mobile_app/presentation/pages/matchmaking/state/matchmaking_page_navigator.dart';
import 'package:meshica_mobile_app/presentation/pages/matchmaking/state/matchmaking_page_state.dart';
import 'package:meshica_mobile_app/presentation/shared/login_account_info/current_user_id_provider.dart';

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

      expect(find.byType(MainTabNavigationBar), findsOneWidget);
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

      expect(find.byType(MainTabNavigationBar), findsNothing);
      expect(find.text(t.tabs.home), findsNothing);
      expect(
        find.bySemanticsLabel(t.matchmaking.searching.semantics),
        findsOneWidget,
      );
    });

    testWidgets('ホームからマッチング経由でチャットへ遷移して戻ると下タブ付きホームを表示する', (
      tester,
    ) async {
      _configureSurfaceSize(tester);
      final chatRepository = _InstantChatRepository();
      addTearDown(chatRepository.close);
      final router = GoRouter(
        initialLocation: AppRoutePaths.home,
        routes: $appRoutes,
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        _RouterTestApp(
          router: router,
          overrides: [
            ..._homeOverrides,
            chatRepositoryProvider.overrideWithValue(chatRepository),
            currentUserIdProvider.overrideWithValue('user-1'),
            matchmakingPageControllerProvider.overrideWithValue(
              const MatchmakingPageState(
                phase: MatchmakingPhase.matched,
                partyId: 'party-1',
                currentUserId: 'user-1',
              ),
            ),
            matchmakingPageNavigatorProvider.overrideWithValue(
              _DirectMatchmakingPageNavigator(router),
            ),
          ],
        ),
      );
      await _pumpRoute(tester);

      unawaited(router.push<void>(AppRoutePaths.matchmaking));
      await _pumpRouteTransition(tester);
      await tester.pump(const Duration(milliseconds: 2300));

      await tester.tap(find.widgetWithText(ElevatedButton, 'グループチャットへ'));
      await _pumpRouteTransition(tester);

      expect(find.byType(TextFormField), findsOneWidget);
      expect(find.text('party-1'), findsNothing);
      expect(find.byIcon(Icons.arrow_back_rounded), findsOneWidget);

      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pump();

      expect(
        find.byType(MainTabNavigationBar, skipOffstage: false),
        findsOneWidget,
      );

      await _pumpRouteTransition(tester);

      expect(
        router.routerDelegate.currentConfiguration.uri.path,
        AppRoutePaths.home,
      );
      expect(find.byType(MainTabNavigationBar), findsOneWidget);
      expect(find.text(t.tabs.home), findsOneWidget);

      router.go(AppRoutePaths.matchmaking);
      await _pumpRouteTransition(tester);

      expect(find.byType(MainTabNavigationBar), findsNothing);
      expect(find.text(t.matchmaking.matched.headline), findsOneWidget);
    });

    testWidgets('ホームから左右スワイプでメインタブを切り替える', (tester) async {
      _configureSurfaceSize(tester);
      final router = GoRouter(
        initialLocation: AppRoutePaths.home,
        routes: $appRoutes,
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        _RouterTestApp(router: router, overrides: _profileOverrides),
      );
      await _pumpRoute(tester);

      await tester.drag(_swipeContainerFinder, const Offset(-420, 0));
      await _pumpRouteTransition(tester);

      expect(
        router.routerDelegate.currentConfiguration.uri.path,
        AppRoutePaths.profile,
      );
      expect(find.text(t.tabs.profile), findsOneWidget);

      await tester.drag(_swipeContainerFinder, const Offset(420, 0));
      await _pumpRouteTransition(tester);

      expect(
        router.routerDelegate.currentConfiguration.uri.path,
        AppRoutePaths.home,
      );
      expect(find.text(t.tabs.home), findsOneWidget);

      await tester.drag(_swipeContainerFinder, const Offset(420, 0));
      await _pumpRouteTransition(tester);

      expect(
        router.routerDelegate.currentConfiguration.uri.path,
        AppRoutePaths.history,
      );
      expect(find.text(t.tabs.history), findsOneWidget);
    });

    testWidgets('メインタブ配下の詳細画面では左右スワイプでタブを切り替えない', (tester) async {
      _configureSurfaceSize(tester);
      final router = GoRouter(
        initialLocation: AppRoutePaths.profile,
        routes: $appRoutes,
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        _RouterTestApp(router: router, overrides: _profileOverrides),
      );
      await _pumpRoute(tester);
      router.go(
        const ProfileEditRoute($extra: _testProfile).location,
        extra: _testProfile,
      );
      await _pumpRouteTransition(tester);

      expect(
        router.routerDelegate.currentConfiguration.uri.path,
        '/profile/edit',
      );

      await tester.drag(_swipeContainerFinder, const Offset(420, 0));
      await _pumpRouteTransition(tester);

      expect(
        router.routerDelegate.currentConfiguration.uri.path,
        '/profile/edit',
      );
    });
  });
}

void _configureSurfaceSize(WidgetTester tester) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 844);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
}

final class _InstantChatRepository implements ChatRepository {
  final StreamController<ChatMessage> _messageEventsController =
      StreamController<ChatMessage>.broadcast();

  Future<void> close() {
    return _messageEventsController.close();
  }

  @override
  Future<List<ChatMessage>> listPartyMessages({
    required String partyId,
    required String currentUserId,
    int limit = 50,
    String? beforeMessageId,
  }) async {
    return const <ChatMessage>[];
  }

  @override
  Future<List<ChatParticipant>> listPartyParticipants({
    required String partyId,
  }) async {
    return const <ChatParticipant>[
      ChatParticipant(userId: 'user-1', name: 'Taro'),
      ChatParticipant(userId: 'user-2', name: 'Hanako'),
    ];
  }

  @override
  Future<ChatMessage> sendPartyMessage({
    required String partyId,
    required String content,
    required String currentUserId,
  }) async {
    final now = DateTime.utc(2026, 4, 30, 12);
    return ChatMessage(
      messageId: 'sent-message',
      partyId: partyId,
      senderId: currentUserId,
      content: content,
      sentAt: now,
      lastUpdatedAt: now,
      isMine: true,
    );
  }

  @override
  Stream<ChatMessage> watchMyMessageEvents({required String currentUserId}) {
    return _messageEventsController.stream;
  }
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
  historyRepositoryProvider.overrideWithValue(const _FakeHistoryRepository()),
  userActivityStatusRepositoryProvider.overrideWithValue(
    const _FakeUserActivityStatusRepository(),
  ),
  overallMatchingStatusRepositoryProvider.overrideWithValue(
    const _FakeOverallMatchingStatusRepository(),
  ),
];

final _profileOverrides = <Override>[
  ..._homeOverrides,
  currentUserIdProvider.overrideWithValue(_testProfile.userId),
  profileRepositoryProvider.overrideWithValue(
    const _FakeProfileRepository(_testProfile),
  ),
];

const _testProfile = Profile(
  userId: 'user-1',
  name: 'Taro',
  organization: OrganizationModel(id: 'org-1', name: 'Meshica'),
  isLoginUser: true,
);

Finder get _swipeContainerFinder {
  return find.byKey(const ValueKey<String>('mainTab.swipeContainer'));
}

final class _FakeUserActivityStatusRepository
    implements UserActivityStatusRepository {
  const _FakeUserActivityStatusRepository();

  @override
  Future<UserActivityStatus> getMyActivityStatus() async {
    return const UserActivityStatus(matchmakingStatus: MatchmakingStatus.none);
  }

  @override
  Stream<UserActivityStatus> watchMyActivityStatus() {
    return Stream.value(
      const UserActivityStatus(matchmakingStatus: MatchmakingStatus.none),
    );
  }

  @override
  Stream<MyBuddy> watchMyBuddy() {
    return Stream.value(const MyBuddy.none());
  }
}

final class _FakeHistoryRepository implements HistoryRepository {
  const _FakeHistoryRepository();

  @override
  Future<List<HistorySummary>> listHistorySummaries() async {
    return const <HistorySummary>[];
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

final class _FakeProfileRepository implements ProfileRepository {
  const _FakeProfileRepository(this.profile);

  final Profile profile;

  @override
  Future<Profile> getUserProfile({required String userId}) async {
    return profile;
  }

  @override
  Future<Profile> updateMyProfile(ProfileUpdateInput input) async {
    return profile.copyWith(
      name: input.name ?? profile.name,
      bio: input.bio ?? profile.bio,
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

final class _DirectMatchmakingPageNavigator
    implements MatchmakingPageNavigator {
  const _DirectMatchmakingPageNavigator(this.router);

  final GoRouter router;

  @override
  void goHome() {
    router.go(const HomeTabRoute().location);
  }

  @override
  void openGroupChat({required String partyId}) {
    unawaited(
      router.pushReplacement<void>(GroupChatRoute(groupId: partyId).location),
    );
  }
}

Future<void> _pumpRoute(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pump();
}

Future<void> _pumpRouteTransition(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump();
}
