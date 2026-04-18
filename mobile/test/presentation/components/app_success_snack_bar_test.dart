import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/core/theme/app_theme.dart';
import 'package:meshica_mobile_app/presentation/components/app_success_snack_bar.dart';

void main() {
  Widget buildTestApp(Widget child) {
    return MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(body: child),
    );
  }

  testWidgets('renders success icon and message', (WidgetTester tester) async {
    await tester.pumpWidget(
      buildTestApp(const AppSuccessSnackBar(message: '保存が完了しました')),
    );

    expect(find.text('保存が完了しました'), findsOneWidget);
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
  });

  testWidgets('shows floating snack bar via helper', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(
        Builder(
          builder: (context) {
            return Center(
              child: FilledButton(
                onPressed: () {
                  showAppSuccessSnackBar(context, message: 'プロフィールを更新しました');
                },
                child: const Text('show'),
              ),
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('show'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.text('プロフィールを更新しました'), findsOneWidget);
  });
}
