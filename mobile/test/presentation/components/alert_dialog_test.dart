import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/core/theme/app_theme.dart';
import 'package:meshica_mobile_app/presentation/components/alert_dialog.dart';
import 'package:meshica_mobile_app/presentation/components/app_alert_dialog.dart';
import 'package:meshica_mobile_app/presentation/components/confirm_alert_dialog.dart';
import 'package:meshica_mobile_app/presentation/components/primary_button.dart';

void main() {
  Widget buildTestApp(Widget child) {
    return MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(body: child),
    );
  }

  testWidgets('renders error alert dialog content and handles taps', (
    WidgetTester tester,
  ) async {
    var tapCount = 0;

    await tester.pumpWidget(
      buildTestApp(
        AlertDialogSheet.error(
          title: 'タイトル',
          message: 'サブタイトル',
          actionLabel: '確認',
          onActionPressed: () => tapCount += 1,
        ),
      ),
    );

    expect(find.text('タイトル'), findsOneWidget);
    expect(find.text('サブタイトル'), findsOneWidget);
    expect(find.text('確認'), findsOneWidget);
    expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);

    await tester.tap(find.byType(PrimaryButton));
    await tester.pump();

    expect(tapCount, 1);
  });

  testWidgets('showAlertDialog uses a dimmed barrier and shows dialog', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Builder(
          builder: (context) {
            return Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () {
                    showAlertDialog<void>(
                      context: context,
                      dialog: AlertDialogSheet.error(
                        title: 'エラー',
                        message: '通信に失敗しました',
                        actionLabel: '確認',
                        onActionPressed: () => Navigator.of(context).pop(),
                      ),
                    );
                  },
                  child: const Text('open'),
                ),
              ),
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    final modalBarrier = tester
        .widgetList<ModalBarrier>(find.byType(ModalBarrier))
        .firstWhere((barrier) => barrier.color != null);

    expect(find.text('エラー'), findsOneWidget);
    expect(find.text('通信に失敗しました'), findsOneWidget);
    expect(modalBarrier.color, equals(Colors.black.withValues(alpha: 0.4)));
  });

  testWidgets('renders confirm alert dialog content and handles both taps', (
    WidgetTester tester,
  ) async {
    var cancelTapCount = 0;
    var confirmTapCount = 0;

    await tester.pumpWidget(
      buildTestApp(
        ConfirmAlertDialogSheet.error(
          title: '確認しますか？',
          message: 'この操作は取り消せません',
          cancelLabel: 'キャンセル',
          onCancelPressed: () => cancelTapCount += 1,
          confirmLabel: 'OK',
          onConfirmPressed: () => confirmTapCount += 1,
        ),
      ),
    );

    expect(find.text('確認しますか？'), findsOneWidget);
    expect(find.text('この操作は取り消せません'), findsOneWidget);
    expect(find.text('キャンセル'), findsOneWidget);
    expect(find.text('OK'), findsOneWidget);
    expect(find.byType(PrimaryButton), findsOneWidget);

    await tester.tap(find.text('キャンセル'));
    await tester.pump();

    await tester.tap(find.byType(PrimaryButton));
    await tester.pump();

    expect(cancelTapCount, 1);
    expect(confirmTapCount, 1);
  });
}
