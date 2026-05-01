import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:hooks_riverpod/misc.dart';
import 'package:meshica_mobile_app/core/theme/app_theme.dart';
import 'package:meshica_mobile_app/domain/model/login_session.dart';
import 'package:meshica_mobile_app/domain/model/organization_model.dart';
import 'package:meshica_mobile_app/domain/model/profile.dart';
import 'package:meshica_mobile_app/domain/repository_interface/auth_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/profile_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/providers.dart';
import 'package:meshica_mobile_app/i18n/strings.g.dart';
import 'package:meshica_mobile_app/presentation/pages/profile/ui/page/profile_page.dart';
import 'package:meshica_mobile_app/presentation/shared/auth/auth_session_controller.dart';
import 'package:meshica_mobile_app/presentation/shared/login_account_info/current_user_id_provider.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import '../../../test_i18n.dart';

@GenerateNiceMocks([MockSpec<ProfileRepository>(), MockSpec<AuthRepository>()])
import 'profile_page_test.mocks.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ProfilePage', () {
    testWidgets('userId未指定かつログイン情報未解決時は案内表示する', (tester) async {
      await tester.pumpWidget(
        _TestApp(
          overrides: [currentUserIdProvider.overrideWithValue(null)],
          child: const ProfilePage(),
        ),
      );
      await _pumpProfileFrame(tester);

      expect(find.text('プロフィールを表示できません'), findsOneWidget);
      expect(
        find.text(
          'ログイン情報を確認できないため、自分のプロフィールをまだ表示できません。ログイン後に再度お試しください。',
        ),
        findsOneWidget,
      );
      expect(find.text('再試行'), findsNothing);
      expect(find.byIcon(Icons.edit_outlined), findsNothing);
      expect(find.text('ログアウト'), findsNothing);
    });

    testWidgets('自分プロフィールでは編集CTAとbioプレースホルダーを表示する', (
      tester,
    ) async {
      final repository = MockProfileRepository();
      when(repository.getUserProfile(userId: 'user-1')).thenAnswer(
        (_) async => const Profile(
          userId: 'user-1',
          name: 'Taro',
          organization: OrganizationModel(id: 'org-1', name: 'Meshica'),
          isLoginUser: true,
        ),
      );

      await tester.pumpWidget(
        _TestApp(
          overrides: [
            profileRepositoryProvider.overrideWithValue(repository),
            currentUserIdProvider.overrideWithValue('user-1'),
          ],
          child: const ProfilePage(),
        ),
      );
      await _pumpProfileFrame(tester);

      expect(find.text('Taro'), findsOneWidget);
      expect(find.text('@user-1'), findsOneWidget);
      expect(find.text('Meshica'), findsOneWidget);
      expect(find.byIcon(Icons.edit_outlined), findsOneWidget);
      expect(find.text('ログアウト'), findsOneWidget);
      expect(find.text('自己紹介はまだ設定されていません。'), findsOneWidget);
      expect(find.byType(CachedNetworkImage), findsNothing);
      expect(
        find.byWidgetPredicate(
          (widget) => widget is Image && widget.image is AssetImage,
        ),
        findsNothing,
      );
    });

    testWidgets('avatarUrlがあるプロフィールでは背景画像にプロフィール画像を使う', (
      tester,
    ) async {
      const avatarUrl = 'https://example.com/avatars/taro.png';
      final repository = MockProfileRepository();
      when(repository.getUserProfile(userId: 'user-1')).thenAnswer(
        (_) async => const Profile(
          userId: 'user-1',
          name: 'Taro',
          organization: OrganizationModel(id: 'org-1', name: 'Meshica'),
          isLoginUser: true,
          avatarUrl: avatarUrl,
        ),
      );

      await tester.pumpWidget(
        _TestApp(
          overrides: [
            profileRepositoryProvider.overrideWithValue(repository),
            currentUserIdProvider.overrideWithValue('user-1'),
          ],
          child: const ProfilePage(),
        ),
      );
      await tester.pump();
      await tester.pump();

      final backgroundImage = tester.widget<CachedNetworkImage>(
        find.byType(CachedNetworkImage),
      );
      expect(backgroundImage.imageUrl, avatarUrl);
    });

    testWidgets('他人プロフィールでは編集CTAを表示しない', (tester) async {
      final repository = MockProfileRepository();
      when(repository.getUserProfile(userId: 'user-2')).thenAnswer(
        (_) async => const Profile(
          userId: 'user-2',
          name: 'Hanako',
          organization: OrganizationModel(id: 'org-2', name: 'Meshica Lab'),
          isLoginUser: false,
          bio: 'Hi',
        ),
      );

      await tester.pumpWidget(
        _TestApp(
          overrides: [profileRepositoryProvider.overrideWithValue(repository)],
          child: const ProfilePage(userId: 'user-2'),
        ),
      );
      await _pumpProfileFrame(tester);

      expect(find.text('Hanako'), findsOneWidget);
      expect(find.text('@user-2'), findsOneWidget);
      expect(find.text('Meshica Lab'), findsOneWidget);
      expect(find.text('Hi'), findsOneWidget);
      expect(find.byIcon(Icons.edit_outlined), findsNothing);
      expect(find.text('ログアウト'), findsNothing);
    });

    testWidgets('ログアウト確認をキャンセルした場合はlogoutを実行しない', (tester) async {
      final profileRepository = MockProfileRepository();
      final authRepository = MockAuthRepository();
      when(profileRepository.getUserProfile(userId: 'user-1')).thenAnswer(
        (_) async => const Profile(
          userId: 'user-1',
          name: 'Taro',
          organization: OrganizationModel(id: 'org-1', name: 'Meshica'),
          isLoginUser: true,
        ),
      );

      await tester.pumpWidget(
        _TestApp(
          overrides: [
            profileRepositoryProvider.overrideWithValue(profileRepository),
            authRepositoryProvider.overrideWithValue(authRepository),
            currentUserIdProvider.overrideWithValue('user-1'),
          ],
          child: const ProfilePage(),
        ),
      );
      await _pumpProfileFrame(tester);

      await tester.tap(find.text('ログアウト'));
      await _pumpProfileFrame(tester);
      expect(find.text('ログアウトしますか？'), findsOneWidget);

      await tester.tap(find.text('キャンセル'));
      await _pumpProfileFrame(tester);

      verifyNever(authRepository.logout());
    });

    testWidgets('shell route配下でもログアウト確認キャンセルでdialogだけ閉じる', (
      tester,
    ) async {
      final profileRepository = MockProfileRepository();
      final authRepository = MockAuthRepository();
      final router = _buildProfileShellRouter();
      addTearDown(router.dispose);
      when(profileRepository.getUserProfile(userId: 'user-1')).thenAnswer(
        (_) async => const Profile(
          userId: 'user-1',
          name: 'Taro',
          organization: OrganizationModel(id: 'org-1', name: 'Meshica'),
          isLoginUser: true,
        ),
      );

      await tester.pumpWidget(
        _RouterTestApp(
          router: router,
          overrides: [
            profileRepositoryProvider.overrideWithValue(profileRepository),
            authRepositoryProvider.overrideWithValue(authRepository),
            currentUserIdProvider.overrideWithValue('user-1'),
          ],
        ),
      );
      await _pumpProfileFrame(tester);

      await tester.tap(find.text('ログアウト'));
      await _pumpProfileFrame(tester);
      expect(find.text('ログアウトしますか？'), findsOneWidget);

      await tester.tap(
        find.descendant(
          of: find.byType(Dialog),
          matching: find.text('キャンセル'),
        ),
      );
      await _pumpProfileFrame(tester);

      expect(tester.takeException(), isNull);
      expect(find.text('ログアウトしますか？'), findsNothing);
      expect(find.text('Taro'), findsOneWidget);
      verifyNever(authRepository.logout());
    });

    testWidgets('shell route配下でもログアウト確認確定でloginへ遷移する', (
      tester,
    ) async {
      final profileRepository = MockProfileRepository();
      final authRepository = MockAuthRepository();
      final router = _buildProfileShellRouter();
      addTearDown(router.dispose);
      when(authRepository.logout()).thenAnswer((_) async {});
      when(profileRepository.getUserProfile(userId: 'user-1')).thenAnswer(
        (_) async => const Profile(
          userId: 'user-1',
          name: 'Taro',
          organization: OrganizationModel(id: 'org-1', name: 'Meshica'),
          isLoginUser: true,
        ),
      );

      await tester.pumpWidget(
        _RouterTestApp(
          router: router,
          overrides: [
            profileRepositoryProvider.overrideWithValue(profileRepository),
            authRepositoryProvider.overrideWithValue(authRepository),
            currentUserIdProvider.overrideWithValue('user-1'),
          ],
        ),
      );
      await _pumpProfileFrame(tester);

      await tester.tap(find.text('ログアウト'));
      await _pumpProfileFrame(tester);
      expect(find.text('ログアウトしますか？'), findsOneWidget);

      await tester.tap(
        find.descendant(
          of: find.byType(Dialog),
          matching: find.text('ログアウト'),
        ),
      );
      await _pumpProfileFrame(tester);

      expect(tester.takeException(), isNull);
      expect(find.text(_loginPlaceholderText), findsOneWidget);
      verify(authRepository.logout()).called(1);
    });

    testWidgets('ログアウト中にログイン情報未解決の案内を挟まずloginへ遷移する', (
      tester,
    ) async {
      final profileRepository = MockProfileRepository();
      final authRepository = MockAuthRepository();
      final logoutCompleter = Completer<void>();
      final router = _buildProfileShellRouter();
      final container = ProviderContainer(
        overrides: [
          profileRepositoryProvider.overrideWithValue(profileRepository),
          authRepositoryProvider.overrideWithValue(authRepository),
        ],
      );
      addTearDown(router.dispose);
      addTearDown(container.dispose);
      when(authRepository.logout()).thenAnswer((_) => logoutCompleter.future);
      when(profileRepository.getUserProfile(userId: 'user-1')).thenAnswer(
        (_) async => const Profile(
          userId: 'user-1',
          name: 'Taro',
          organization: OrganizationModel(id: 'org-1', name: 'Meshica'),
          isLoginUser: true,
        ),
      );
      container
          .read(authSessionControllerProvider.notifier)
          .setSession(_loginSession);

      await tester.pumpWidget(
        _RouterTestAppWithContainer(router: router, container: container),
      );
      await _pumpProfileFrame(tester);

      await tester.tap(find.text('ログアウト'));
      await _pumpProfileFrame(tester);
      await tester.tap(
        find.descendant(
          of: find.byType(Dialog),
          matching: find.text('ログアウト'),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('プロフィールを表示できません'), findsNothing);
      expect(find.text('Taro'), findsOneWidget);

      logoutCompleter.complete();
      await tester.pump();
      expect(find.text('プロフィールを表示できません'), findsNothing);
      await _pumpProfileFrame(tester);

      expect(find.text(_loginPlaceholderText), findsOneWidget);
      expect(container.read(authSessionControllerProvider), isNull);
      verify(authRepository.logout()).called(1);
    });

    testWidgets('取得失敗時はエラー表示と再試行CTAを出す', (tester) async {
      final repository = MockProfileRepository();
      when(repository.getUserProfile(userId: 'user-2')).thenAnswer(
        (_) async {
          throw const FormatException('load failed');
        },
      );

      await tester.pumpWidget(
        _TestApp(
          overrides: [profileRepositoryProvider.overrideWithValue(repository)],
          child: const ProfilePage(userId: 'user-2'),
        ),
      );
      await _pumpProfileFrame(tester);

      expect(tester.takeException(), isNull);

      expect(find.text('再試行'), findsOneWidget);
      expect(find.text('load failed'), findsOneWidget);
    });
  });
}

GoRouter _buildProfileShellRouter() {
  return GoRouter(
    initialLocation: '/profile',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => navigationShell,
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/history',
                builder: (context, state) => const Scaffold(
                  body: Center(child: Text('History Placeholder')),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const Scaffold(
                  body: Center(child: Text('Home Placeholder')),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfilePage(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const Scaffold(
          body: Center(child: Text(_loginPlaceholderText)),
        ),
      ),
    ],
  );
}

Future<void> _pumpProfileFrame(WidgetTester tester) async {
  await tester.pumpAndSettle();
}

class _TestApp extends StatelessWidget {
  const _TestApp({
    required this.overrides,
    required this.child,
  });

  final List<Override> overrides;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return buildLocalizedTestApp(
      overrides: overrides,
      child: child,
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

class _RouterTestAppWithContainer extends StatelessWidget {
  const _RouterTestAppWithContainer({
    required this.router,
    required this.container,
  });

  final GoRouter router;
  final ProviderContainer container;

  @override
  Widget build(BuildContext context) {
    LocaleSettings.setLocale(AppLocale.ja);

    return TranslationProvider(
      child: UncontrolledProviderScope(
        container: container,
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
      ),
    );
  }
}

const _loginPlaceholderText = 'Login Placeholder';

final _loginSession = LoginSession(
  userId: 'user-1',
  accessToken: 'access-token',
  refreshToken: 'refresh-token',
  accessTokenExpiresAt: DateTime.utc(2026, 4, 30, 12),
  tokenEndpoint: Uri.parse('https://auth.example.com/oauth2/token'),
  clientId: 'client-1',
);
