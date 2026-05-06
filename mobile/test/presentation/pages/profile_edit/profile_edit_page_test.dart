import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:hooks_riverpod/misc.dart';
import 'package:meshica_mobile_app/core/theme/app_theme.dart';
import 'package:meshica_mobile_app/domain/model/image_upload.dart';
import 'package:meshica_mobile_app/domain/model/login_session.dart';
import 'package:meshica_mobile_app/domain/model/organization_model.dart';
import 'package:meshica_mobile_app/domain/model/picked_local_image_file.dart';
import 'package:meshica_mobile_app/domain/model/profile.dart';
import 'package:meshica_mobile_app/domain/repository_interface/auth_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/avatar_upload_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/image_upload_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/local_image_picker_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/profile_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/providers.dart';
import 'package:meshica_mobile_app/i18n/strings.g.dart';
import 'package:meshica_mobile_app/presentation/pages/profile_edit/ui/page/profile_edit_page.dart';
import 'package:meshica_mobile_app/presentation/shared/auth/auth_session_controller.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import '../../../test_i18n.dart';

@GenerateNiceMocks([MockSpec<AuthRepository>(), MockSpec<ProfileRepository>()])
import 'profile_edit_page_test.mocks.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ProfileEditPage', () {
    testWidgets('初期値を表示し、変更があると保存CTAを有効化する', (tester) async {
      final repository = MockProfileRepository();

      await tester.pumpWidget(
        _TestApp(
          overrides: [profileRepositoryProvider.overrideWithValue(repository)],
          child: const ProfileEditPage(initialProfile: _initialProfile),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Taro'), findsOneWidget);
      expect(find.text('Meshica'), findsOneWidget);
      expect(find.text('ログアウト'), findsOneWidget);
      expect(_saveButton(tester).onPressed, isNull);

      await tester.enterText(find.byType(TextField).first, 'Updated Taro');
      await tester.pump();

      expect(_saveButton(tester).onPressed, isNotNull);
    });

    testWidgets('ヘッダータイトルは画面中央に表示される', (tester) async {
      addTearDown(() async {
        await tester.binding.setSurfaceSize(null);
      });
      await tester.binding.setSurfaceSize(const Size(393, 852));

      final repository = MockProfileRepository();

      await tester.pumpWidget(
        _TestApp(
          overrides: [profileRepositoryProvider.overrideWithValue(repository)],
          child: const ProfileEditPage(initialProfile: _initialProfile),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.getCenter(find.text('編集')).dx, closeTo(393 / 2, 1));
    });

    testWidgets('nameとbioの文字数上限を表示し、上限を超える入力を抑止する', (tester) async {
      final repository = MockProfileRepository();

      await tester.pumpWidget(
        _TestApp(
          overrides: [profileRepositoryProvider.overrideWithValue(repository)],
          child: const ProfileEditPage(initialProfile: _initialProfile),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('4 / 50'), findsOneWidget);
      expect(find.text('5 / 500'), findsOneWidget);

      await tester.enterText(
        find.byType(TextField).first,
        List.filled(60, 'a').join(),
      );
      await tester.pump();

      final nameField = tester.widget<TextField>(find.byType(TextField).first);
      expect(nameField.controller?.text.runes.length, 50);
      expect(find.text('50 / 50'), findsOneWidget);

      await tester.enterText(
        find.byType(TextField).at(1),
        List.filled(510, 'あ').join(),
      );
      await tester.pump();

      final bioField = tester.widget<TextField>(find.byType(TextField).at(1));
      expect(bioField.controller?.text.runes.length, 500);
      expect(find.text('500 / 500'), findsOneWidget);
    });

    testWidgets('画像変更CTAから画像ライブラリとカメラ撮影を選べる', (tester) async {
      final repository = MockProfileRepository();

      await tester.pumpWidget(
        _TestApp(
          overrides: [profileRepositoryProvider.overrideWithValue(repository)],
          child: const ProfileEditPage(initialProfile: _initialProfile),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('プロフィール画像を変更'));
      await tester.pumpAndSettle();

      expect(find.text('プロフィール画像を選択'), findsOneWidget);
      expect(find.text('画像ライブラリから選択'), findsOneWidget);
      expect(find.text('カメラで撮影'), findsOneWidget);
    });

    testWidgets('ログアウト確認をキャンセルした場合はlogoutを実行しない', (tester) async {
      final profileRepository = MockProfileRepository();
      final authRepository = MockAuthRepository();

      await tester.pumpWidget(
        _TestApp(
          overrides: [
            profileRepositoryProvider.overrideWithValue(profileRepository),
            authRepositoryProvider.overrideWithValue(authRepository),
          ],
          child: const ProfileEditPage(initialProfile: _initialProfile),
        ),
      );
      await tester.pumpAndSettle();

      await _tapLogoutButton(tester);
      expect(find.text('ログアウトしますか？'), findsOneWidget);

      await tester.tap(find.text('キャンセル'));
      await tester.pumpAndSettle();

      expect(find.text('ログアウトしますか？'), findsNothing);
      expect(find.text('Taro'), findsOneWidget);
      verifyNever(authRepository.logout());
    });

    testWidgets('shell route配下でもログアウト確認確定でloginへ遷移する', (
      tester,
    ) async {
      final profileRepository = MockProfileRepository();
      final authRepository = MockAuthRepository();
      final router = _buildProfileEditRouter();
      addTearDown(router.dispose);
      when(authRepository.logout()).thenAnswer((_) async {});

      await tester.pumpWidget(
        _RouterTestApp(
          router: router,
          overrides: [
            profileRepositoryProvider.overrideWithValue(profileRepository),
            authRepositoryProvider.overrideWithValue(authRepository),
          ],
        ),
      );
      await tester.pumpAndSettle();

      await _tapLogoutButton(tester);
      expect(find.text('ログアウトしますか？'), findsOneWidget);

      await tester.tap(
        find.descendant(
          of: find.byType(Dialog),
          matching: find.text('ログアウト'),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text(_loginPlaceholderText), findsOneWidget);
      verify(authRepository.logout()).called(1);
    });

    testWidgets('ログアウト中は編集画面を維持し完了後にloginへ遷移する', (
      tester,
    ) async {
      final profileRepository = MockProfileRepository();
      final authRepository = MockAuthRepository();
      final logoutCompleter = Completer<void>();
      final router = _buildProfileEditRouter();
      final container = ProviderContainer(
        overrides: [
          profileRepositoryProvider.overrideWithValue(profileRepository),
          authRepositoryProvider.overrideWithValue(authRepository),
        ],
      );
      addTearDown(router.dispose);
      addTearDown(container.dispose);
      when(authRepository.logout()).thenAnswer((_) => logoutCompleter.future);
      container
          .read(authSessionControllerProvider.notifier)
          .setSession(_loginSession);

      await tester.pumpWidget(
        _RouterTestAppWithContainer(router: router, container: container),
      );
      await tester.pumpAndSettle();

      await _tapLogoutButton(tester);
      await tester.tap(
        find.descendant(
          of: find.byType(Dialog),
          matching: find.text('ログアウト'),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(ProfileEditPage), findsOneWidget);
      expect(find.text('Taro'), findsOneWidget);

      logoutCompleter.complete();
      await tester.pump();
      await tester.pumpAndSettle();

      expect(find.text(_loginPlaceholderText), findsOneWidget);
      expect(container.read(authSessionControllerProvider), isNull);
      verify(authRepository.logout()).called(1);
    });

    testWidgets('保存失敗時も入力値を保持したままエラー表示する', (tester) async {
      final repository = MockProfileRepository();
      when(
        repository.updateMyProfile(
          const ProfileUpdateInput(name: 'Updated Taro'),
        ),
      ).thenAnswer((_) async {
        throw const FormatException('save failed');
      });

      await tester.pumpWidget(
        _TestApp(
          overrides: [profileRepositoryProvider.overrideWithValue(repository)],
          child: const ProfileEditPage(initialProfile: _initialProfile),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).first, 'Updated Taro');
      await tester.pump();
      await tester.tap(find.text('保存'));
      await tester.pumpAndSettle();

      expect(find.text('Updated Taro'), findsOneWidget);
      expect(find.text('save failed'), findsOneWidget);
    });

    testWidgets('system back時にavatar更新後のプロフィールを戻り値で返す', (
      tester,
    ) async {
      final repository = MockProfileRepository();

      await tester.pumpWidget(
        _TestApp(
          overrides: [
            profileRepositoryProvider.overrideWithValue(repository),
            localImagePickerRepositoryProvider.overrideWithValue(
              _FakeLocalImagePickerRepository(),
            ),
            imageUploadRepositoryProvider.overrideWithValue(
              _FakeImageUploadRepository(),
            ),
            avatarUploadRepositoryProvider.overrideWithValue(
              _FakeAvatarUploadRepository(),
            ),
          ],
          child: const _NavigationHarness(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('編集を開く'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('プロフィール画像を変更'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('画像ライブラリから選択'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(
        find.text('returned:https://example.com/avatar.png'),
        findsOneWidget,
      );
    });

    testWidgets('avatar upload中のsystem backでは画面を閉じない', (tester) async {
      final repository = MockProfileRepository();
      final uploadCompleter = Completer<void>();

      await tester.pumpWidget(
        _TestApp(
          overrides: [
            profileRepositoryProvider.overrideWithValue(repository),
            localImagePickerRepositoryProvider.overrideWithValue(
              _FakeLocalImagePickerRepository(),
            ),
            imageUploadRepositoryProvider.overrideWithValue(
              _FakeImageUploadRepository(uploadCompleter: uploadCompleter),
            ),
            avatarUploadRepositoryProvider.overrideWithValue(
              _FakeAvatarUploadRepository(),
            ),
          ],
          child: const _NavigationHarness(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('編集を開く'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('プロフィール画像を変更'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('画像ライブラリから選択'));
      await tester.pump();

      await tester.binding.handlePopRoute();
      await tester.pump();

      expect(find.byType(ProfileEditPage), findsOneWidget);
      expect(find.text('returned:null'), findsNothing);

      uploadCompleter.complete();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
    });
  });
}

GoRouter _buildProfileEditRouter() {
  return GoRouter(
    initialLocation: '/profile/edit',
    routes: [
      GoRoute(
        path: '/profile/edit',
        builder: (context, state) => const ProfileEditPage(
          initialProfile: _initialProfile,
        ),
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

TextButton _saveButton(WidgetTester tester) {
  return tester.widget<TextButton>(
    find.ancestor(of: find.text('保存'), matching: find.byType(TextButton)),
  );
}

Future<void> _tapLogoutButton(WidgetTester tester) async {
  final logoutButton = find.text('ログアウト');
  await tester.ensureVisible(logoutButton);
  await tester.pumpAndSettle();
  await tester.tap(logoutButton);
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
    return buildLocalizedTestApp(overrides: overrides, child: child);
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

const _initialProfile = Profile(
  userId: 'user-1',
  name: 'Taro',
  organization: OrganizationModel(id: 'org-1', name: 'Meshica'),
  isLoginUser: true,
  bio: 'Hello',
);

const _pickedImage = PickedLocalImageFile(
  filePath: '/tmp/picked.png',
  filename: 'picked.png',
  contentType: 'image/png',
  sizeBytes: 456,
);

const _editedImage = PickedLocalImageFile(
  filePath: '/tmp/avatar.png',
  filename: 'avatar.png',
  contentType: 'image/png',
  sizeBytes: 123,
);

const _candidate = ImageUploadCandidate(
  filePath: '/tmp/avatar.png',
  filename: 'avatar.png',
  contentType: 'image/png',
  sizeBytes: 123,
);

final _presignedPost = ImageUploadPresignedPost(
  presignedPostUrl: Uri.parse('https://example.com/upload'),
  formFields: const {'key': 'users/u1/avatar.png'},
  objectKey: 'users/u1/avatar.png',
  expiresAt: DateTime.utc(2026, 5, 1, 12, 5),
  maxSizeBytes: 1024,
  allowedContentType: 'image/png',
);

const _updatedAvatarProfile = Profile(
  userId: 'user-1',
  name: 'Taro',
  organization: OrganizationModel(id: 'org-1', name: 'Meshica'),
  isLoginUser: true,
  bio: 'Hello',
  avatarUrl: 'https://example.com/avatar.png',
);

final _loginSession = LoginSession(
  userId: 'user-1',
  accessToken: 'access-token',
  refreshToken: 'refresh-token',
  accessTokenExpiresAt: DateTime.utc(2026, 4, 30, 12),
  tokenEndpoint: Uri.parse('https://auth.example.com/oauth2/token'),
  clientId: 'client-1',
);

class _NavigationHarness extends StatefulWidget {
  const _NavigationHarness();

  @override
  State<_NavigationHarness> createState() => _NavigationHarnessState();
}

class _NavigationHarnessState extends State<_NavigationHarness> {
  Profile? _returnedProfile;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          TextButton(
            onPressed: () async {
              final returnedProfile = await Navigator.of(context).push<Profile>(
                MaterialPageRoute(
                  builder: (_) => const ProfileEditPage(
                    initialProfile: _initialProfile,
                  ),
                ),
              );
              if (!mounted) {
                return;
              }
              setState(() {
                _returnedProfile = returnedProfile;
              });
            },
            child: const Text('編集を開く'),
          ),
          Text('returned:${_returnedProfile?.avatarUrl ?? 'null'}'),
        ],
      ),
    );
  }
}

final class _FakeLocalImagePickerRepository
    implements LocalImagePickerRepository {
  @override
  Future<PickedLocalImageFile?> pickImage({
    required LocalImagePickSource source,
  }) async {
    return _pickedImage;
  }

  @override
  Future<PickedLocalImageFile?> editImage({
    required PickedLocalImageFile image,
    required LocalImageEditOptions options,
    LocalImageEditPhaseChanged? onPhaseChanged,
  }) async {
    onPhaseChanged?.call(LocalImageEditPhase.processing);
    return _editedImage;
  }
}

final class _FakeImageUploadRepository implements ImageUploadRepository {
  _FakeImageUploadRepository({this.uploadCompleter});

  final Completer<void>? uploadCompleter;

  @override
  Future<void> upload({
    required ImageUploadCandidate candidate,
    required ImageUploadPresignedPost presignedPost,
    ImageUploadProgressCallback? onProgress,
  }) async {
    expect(candidate, _candidate);
    expect(presignedPost, _presignedPost);
    onProgress?.call(const ImageUploadProgress(sentBytes: 1, totalBytes: 2));
    await uploadCompleter?.future;
  }
}

final class _FakeAvatarUploadRepository implements AvatarUploadRepository {
  @override
  Future<ImageUploadPresignedPost> createMyAvatarUpload({
    required ImageUploadCandidate candidate,
  }) async {
    expect(candidate, _candidate);
    return _presignedPost;
  }

  @override
  Future<Profile> finalizeMyAvatarUpload({required String objectKey}) async {
    expect(objectKey, _presignedPost.objectKey);
    return _updatedAvatarProfile;
  }
}
