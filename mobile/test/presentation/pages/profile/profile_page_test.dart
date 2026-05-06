import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/misc.dart';
import 'package:meshica_mobile_app/domain/model/organization_model.dart';
import 'package:meshica_mobile_app/domain/model/profile.dart';
import 'package:meshica_mobile_app/domain/repository_interface/profile_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/providers.dart';
import 'package:meshica_mobile_app/presentation/pages/profile/ui/page/profile_page.dart';
import 'package:meshica_mobile_app/presentation/shared/login_account_info/current_user_id_provider.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import '../../../test_i18n.dart';

@GenerateNiceMocks([MockSpec<ProfileRepository>()])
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
      expect(find.byIcon(Icons.settings_rounded), findsNothing);
      expect(find.text('ログアウト'), findsNothing);
    });

    testWidgets('自分プロフィールでは設定CTAとbioプレースホルダーを表示する', (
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
      expect(find.text('@user-1'), findsNothing);
      expect(find.text('Meshica'), findsOneWidget);
      expect(find.byIcon(Icons.settings_rounded), findsOneWidget);
      expect(find.text('ログアウト'), findsNothing);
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
      expect(find.text('@user-2'), findsNothing);
      expect(find.text('Meshica Lab'), findsOneWidget);
      expect(find.text('Hi'), findsOneWidget);
      expect(find.byIcon(Icons.settings_rounded), findsNothing);
      expect(find.text('ログアウト'), findsNothing);
    });

    testWidgets('長いnameは1行で省略し、長いbioは折り畳みと展開ができる', (tester) async {
      const longName = 'Meshica Very Long Profile Display Name Taro Yamada';
      final longBio = List.filled(16, 'ランチをきっかけに部署横断でつながりたいです').join('。');
      final repository = MockProfileRepository();
      when(repository.getUserProfile(userId: 'user-2')).thenAnswer(
        (_) async => Profile(
          userId: 'user-2',
          name: longName,
          organization: const OrganizationModel(
            id: 'org-2',
            name: 'Meshica Lab',
          ),
          isLoginUser: false,
          bio: longBio,
        ),
      );

      await tester.pumpWidget(
        _TestApp(
          overrides: [profileRepositoryProvider.overrideWithValue(repository)],
          child: const ProfilePage(userId: 'user-2'),
        ),
      );
      await _pumpProfileFrame(tester);

      final nameText = tester.widget<Text>(find.text(longName));
      expect(nameText.maxLines, 1);
      expect(nameText.overflow, TextOverflow.ellipsis);

      final collapsedBioText = tester.widget<Text>(find.text(longBio));
      expect(collapsedBioText.maxLines, 3);
      expect(collapsedBioText.overflow, TextOverflow.ellipsis);
      expect(
        find.ancestor(
          of: find.text(longBio),
          matching: find.byType(SingleChildScrollView),
        ),
        findsOneWidget,
      );
      expect(find.byType(AnimatedSize), findsOneWidget);
      expect(find.byType(TextButton), findsOneWidget);
      expect(find.text('もっと見る'), findsOneWidget);

      await tester.tap(find.text('もっと見る'));
      await tester.pumpAndSettle();

      final expandedBioText = tester.widget<Text>(find.text(longBio));
      expect(expandedBioText.maxLines, isNull);
      expect(
        find.ancestor(
          of: find.text(longBio),
          matching: find.byType(SingleChildScrollView),
        ),
        findsNWidgets(2),
      );
      expect(find.text('閉じる'), findsOneWidget);

      await tester.tap(find.text('閉じる'));
      await tester.pumpAndSettle();

      final recollapsedBioText = tester.widget<Text>(find.text(longBio));
      expect(recollapsedBioText.maxLines, 3);
      expect(recollapsedBioText.overflow, TextOverflow.ellipsis);
      expect(
        find.ancestor(
          of: find.text(longBio),
          matching: find.byType(SingleChildScrollView),
        ),
        findsOneWidget,
      );
    });

    testWidgets('小さい画面ではプロフィール本文をスクロールできる', (tester) async {
      addTearDown(() async {
        await tester.binding.setSurfaceSize(null);
      });
      await tester.binding.setSurfaceSize(const Size(393, 360));

      final longBio = List.filled(20, 'ランチをきっかけに部署横断でつながりたいです').join('。');
      final repository = MockProfileRepository();
      when(repository.getUserProfile(userId: 'user-2')).thenAnswer(
        (_) async => Profile(
          userId: 'user-2',
          name: 'Hanako',
          organization: const OrganizationModel(
            id: 'org-2',
            name: 'Meshica Lab',
          ),
          isLoginUser: false,
          bio: longBio,
        ),
      );

      await tester.pumpWidget(
        _TestApp(
          overrides: [profileRepositoryProvider.overrideWithValue(repository)],
          child: const ProfilePage(userId: 'user-2'),
        ),
      );
      await _pumpProfileFrame(tester);

      expect(tester.takeException(), isNull);
      expect(find.byType(SingleChildScrollView), findsOneWidget);

      await tester.tap(find.text('もっと見る'));
      await tester.pumpAndSettle();
      await tester.drag(
        find.byType(SingleChildScrollView).first,
        const Offset(0, -120),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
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
