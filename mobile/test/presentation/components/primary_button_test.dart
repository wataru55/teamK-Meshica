import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/core/theme/app_theme.dart';
import 'package:meshica_mobile_app/presentation/components/primary_button.dart';

void main() {
  Widget buildTestApp(Widget child) {
    return MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(body: child),
    );
  }

  testWidgets('renders label and handles taps when not loading', (
    WidgetTester tester,
  ) async {
    var tapCount = 0;

    await tester.pumpWidget(
      buildTestApp(PrimaryButton(label: '続ける', onPressed: () => tapCount += 1)),
    );

    expect(find.text('続ける'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);

    await tester.tap(find.byType(PrimaryButton));
    await tester.pump();

    expect(tapCount, 1);
  });

  testWidgets('shows loading indicator and disables taps while loading', (
    WidgetTester tester,
  ) async {
    var tapCount = 0;

    await tester.pumpWidget(
      buildTestApp(
        PrimaryButton(
          label: '送信する',
          onPressed: () => tapCount += 1,
          isLoading: true,
        ),
      ),
    );

    expect(find.text('送信する'), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.tap(find.byType(PrimaryButton));
    await tester.pump();

    expect(tapCount, 0);
  });
}
