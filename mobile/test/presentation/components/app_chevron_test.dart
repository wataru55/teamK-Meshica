import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/core/theme/app_color_tokens.dart';
import 'package:meshica_mobile_app/core/theme/app_theme.dart';
import 'package:meshica_mobile_app/presentation/components/app_chevron.dart';

void main() {
  Widget buildTestApp(Widget child) {
    return MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(body: Center(child: child)),
    );
  }

  testWidgets('uses brand primary color and default size by default', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildTestApp(const AppChevron()));

    final icon = tester.widget<Icon>(find.byIcon(Icons.chevron_right_rounded));
    final rotatedBox = tester.widget<RotatedBox>(find.byType(RotatedBox));

    expect(icon.color, AppColorTokens.light.brandPrimary);
    expect(icon.size, 22);
    expect(rotatedBox.quarterTurns, 0);
  });

  testWidgets('supports custom color and size', (WidgetTester tester) async {
    await tester.pumpWidget(
      buildTestApp(
        const AppChevron(
          color: Colors.orange,
          size: 28,
        ),
      ),
    );

    final icon = tester.widget<Icon>(find.byIcon(Icons.chevron_right_rounded));

    expect(icon.color, Colors.orange);
    expect(icon.size, 28);
  });

  const directionQuarterTurns = <AppChevronDirection, int>{
    AppChevronDirection.right: 0,
    AppChevronDirection.left: 2,
    AppChevronDirection.up: 3,
    AppChevronDirection.down: 1,
  };

  for (final entry in directionQuarterTurns.entries) {
    testWidgets('rotates to ${entry.key.name}', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestApp(AppChevron(direction: entry.key)),
      );

      final rotatedBox = tester.widget<RotatedBox>(find.byType(RotatedBox));

      expect(rotatedBox.quarterTurns, entry.value);
    });
  }
}
