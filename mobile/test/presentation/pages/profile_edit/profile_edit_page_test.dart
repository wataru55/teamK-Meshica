import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:hooks_riverpod/misc.dart';
import 'package:meshica_mobile_app/core/theme/app_theme.dart';
import 'package:meshica_mobile_app/domain/model/organization_model.dart';
import 'package:meshica_mobile_app/domain/model/profile.dart';
import 'package:meshica_mobile_app/domain/repository_interface/profile_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/providers.dart';
import 'package:meshica_mobile_app/presentation/pages/profile_edit/ui/page/profile_edit_page.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

@GenerateNiceMocks([MockSpec<ProfileRepository>()])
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
      expect(_saveButton(tester).onPressed, isNull);

      await tester.enterText(find.byType(TextField).first, 'Updated Taro');
      await tester.pump();

      expect(_saveButton(tester).onPressed, isNotNull);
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
  });
}

TextButton _saveButton(WidgetTester tester) {
  return tester.widget<TextButton>(
    find.ancestor(of: find.text('保存'), matching: find.byType(TextButton)),
  );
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

const _initialProfile = Profile(
  userId: 'user-1',
  name: 'Taro',
  organization: OrganizationModel(id: 'org-1', name: 'Meshica'),
  isLoginUser: true,
  bio: 'Hello',
);
