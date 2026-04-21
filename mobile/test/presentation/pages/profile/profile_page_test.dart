import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:hooks_riverpod/misc.dart';
import 'package:meshica_mobile_app/core/theme/app_theme.dart';
import 'package:meshica_mobile_app/domain/model/organization_model.dart';
import 'package:meshica_mobile_app/domain/model/profile.dart';
import 'package:meshica_mobile_app/domain/repository_interface/profile_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/providers.dart';
import 'package:meshica_mobile_app/presentation/pages/profile/ui/page/profile_page.dart';
import 'package:meshica_mobile_app/presentation/shared/login_account_info/current_user_id_provider.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

@GenerateNiceMocks([MockSpec<ProfileRepository>()])
import 'profile_page_test.mocks.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ProfilePage', () {
    testWidgets('userId未指定かつログイン情報未解決時は案内表示する', (tester) async {
      await tester.pumpWidget(
        const _TestApp(overrides: [], child: ProfilePage()),
      );
      await tester.pumpAndSettle();

      expect(find.text('プロフィールを表示できません'), findsOneWidget);
      expect(
        find.text(
          'ログイン情報を確認できないため、自分のプロフィールをまだ表示できません。ログイン後に再度お試しください。',
        ),
        findsOneWidget,
      );
      expect(find.text('再試行'), findsNothing);
      expect(find.byIcon(Icons.edit_outlined), findsNothing);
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
      await tester.pumpAndSettle();

      expect(find.text('Taro'), findsOneWidget);
      expect(find.text('@user-1'), findsOneWidget);
      expect(find.text('Meshica'), findsOneWidget);
      expect(find.byIcon(Icons.edit_outlined), findsOneWidget);
      expect(find.text('自己紹介はまだ設定されていません。'), findsOneWidget);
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
      await tester.pumpAndSettle();

      expect(find.text('Hanako'), findsOneWidget);
      expect(find.text('@user-2'), findsOneWidget);
      expect(find.text('Meshica Lab'), findsOneWidget);
      expect(find.text('Hi'), findsOneWidget);
      expect(find.byIcon(Icons.edit_outlined), findsNothing);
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
      await tester.pumpAndSettle();

      expect(find.text('load failed'), findsOneWidget);
      expect(find.text('再試行'), findsOneWidget);
    });
  });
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
    return ProviderScope(
      overrides: overrides,
      child: MaterialApp(theme: AppTheme.light(), home: child),
    );
  }
}
