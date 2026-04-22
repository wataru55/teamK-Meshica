import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/core/theme/app_color_tokens.dart';
import 'package:meshica_mobile_app/core/theme/app_theme.dart';
import 'package:meshica_mobile_app/presentation/components/app_divider.dart';

void main() {
  Widget buildTestApp(Widget child) {
    return MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(body: Center(child: child)),
    );
  }

  testWidgets('uses default app divider styling', (WidgetTester tester) async {
    await tester.pumpWidget(buildTestApp(const AppDivider()));

    final divider = tester.widget<Divider>(find.byType(Divider));

    expect(divider.height, 1);
    expect(divider.thickness, 1);
    expect(
      divider.color,
      AppColorTokens.light.surfaceBorder.withValues(alpha: 0.7),
    );
  });

  testWidgets('supports custom height thickness and color', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(
        const AppDivider(
          height: 12,
          thickness: 3,
          color: Colors.orange,
        ),
      ),
    );

    final divider = tester.widget<Divider>(find.byType(Divider));

    expect(divider.height, 12);
    expect(divider.thickness, 3);
    expect(divider.color, Colors.orange);
  });
}
