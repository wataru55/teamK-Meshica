import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/core/theme/app_theme.dart';
import 'package:meshica_mobile_app/presentation/components/error_state_view.dart';
import 'package:meshica_mobile_app/presentation/components/primary_button.dart';

void main() {
  Widget buildTestApp(Widget child) {
    return MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(body: child),
    );
  }

  void configureSurfaceSize(WidgetTester tester, {required Size size}) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
  }

  Future<void> pumpErrorStateView(
    WidgetTester tester, {
    required Object error,
    String? primaryLabel,
    IconData? primaryIcon,
  }) async {
    await tester.pumpWidget(
      buildTestApp(
        ErrorStateView(
          error: error,
          primaryLabel: primaryLabel,
          primaryIcon: primaryIcon,
          onPressed: () async {},
        ),
      ),
    );
  }

  testWidgets('renders predefined copy for AppException types', (
    WidgetTester tester,
  ) async {
    configureSurfaceSize(tester, size: const Size(375, 667));

    final cases = <({Exception error, String title, String content})>[
      (
        error: const NetworkException(message: 'network'),
        title: '通信に失敗しました',
        content: 'ネットワーク接続を確認して、もう一度お試しください。',
      ),
      (
        error: const AuthException(message: 'auth'),
        title: 'ログインの有効期限が切れました',
        content: '再度ログインしてから、もう一度お試しください。',
      ),
      (
        error: const PermissionException(message: 'permission'),
        title: 'この操作は利用できません',
        content: 'この機能を利用する権限がありません。',
      ),
      (
        error: const NotFoundException(message: 'not found'),
        title: '情報が見つかりませんでした',
        content: '表示しようとした情報は現在利用できません。',
      ),
      (
        error: const ValidationException(message: 'validation'),
        title: '入力内容を確認してください',
        content: '入力内容に不足または誤りがあります。',
      ),
      (
        error: const DomainException(message: 'domain'),
        title: 'この操作は完了できませんでした',
        content: '条件を確認して、もう一度お試しください。',
      ),
      (
        error: const RequestCanceledException(message: 'request canceled'),
        title: '処理を中断しました',
        content: '必要であれば、もう一度操作してください。',
      ),
      (
        error: const UnknownDomainException(message: 'unknown'),
        title: '予期しないエラーが発生しました',
        content: 'しばらくしてから、もう一度お試しください。',
      ),
    ];

    for (final testCase in cases) {
      await pumpErrorStateView(tester, error: testCase.error);

      expect(
        find.text(testCase.title),
        findsOneWidget,
        reason: '${testCase.error.runtimeType} title',
      );
      expect(
        find.text(testCase.content),
        findsOneWidget,
        reason: '${testCase.error.runtimeType} content',
      );
      expect(find.widgetWithText(PrimaryButton, '再試行'), findsOneWidget);
    }
  });

  testWidgets('falls back to unknown copy for non Exception object', (
    WidgetTester tester,
  ) async {
    configureSurfaceSize(tester, size: const Size(375, 667));

    await pumpErrorStateView(tester, error: 'unexpected');

    expect(find.text('予期しないエラーが発生しました'), findsOneWidget);
    expect(find.text('しばらくしてから、もう一度お試しください。'), findsOneWidget);
    expect(find.widgetWithText(PrimaryButton, '再試行'), findsOneWidget);
  });

  testWidgets('primary button label and icon can be overridden', (
    WidgetTester tester,
  ) async {
    configureSurfaceSize(tester, size: const Size(375, 667));

    await pumpErrorStateView(
      tester,
      error: const NetworkException(message: 'network'),
      primaryLabel: 'ホームへ戻る',
      primaryIcon: Icons.home_rounded,
    );

    expect(find.widgetWithText(PrimaryButton, 'ホームへ戻る'), findsOneWidget);
    expect(find.byIcon(Icons.home_rounded), findsOneWidget);
    expect(find.widgetWithText(PrimaryButton, '再試行'), findsNothing);
  });

  testWidgets('does not overflow or introduce scrolling on iPhone 8', (
    WidgetTester tester,
  ) async {
    configureSurfaceSize(tester, size: const Size(375, 667));
    await pumpErrorStateView(
      tester,
      error: const NetworkException(message: 'network'),
    );

    await tester.pump();

    final buttonRect = tester.getRect(
      find.widgetWithText(PrimaryButton, '再試行'),
    );

    expect(find.byType(Scrollable), findsNothing);
    expect(buttonRect.bottom <= 667, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('does not overflow on iPhone 16 Pro sized screens', (
    WidgetTester tester,
  ) async {
    configureSurfaceSize(tester, size: const Size(402, 874));
    await pumpErrorStateView(
      tester,
      error: const NetworkException(message: 'network'),
    );

    await tester.pump();

    final buttonRect = tester.getRect(
      find.widgetWithText(PrimaryButton, '再試行'),
    );

    expect(find.byType(Scrollable), findsNothing);
    expect(buttonRect.bottom <= 874, isTrue);
    expect(tester.takeException(), isNull);
  });
}
