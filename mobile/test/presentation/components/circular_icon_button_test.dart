import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/core/theme/app_theme.dart';
import 'package:meshica_mobile_app/presentation/components/circular_icon_button.dart';

void main() {
  Widget buildTestApp(Widget child) {
    return MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(body: Center(child: child)),
    );
  }

  testWidgets('renders the requested size, icon, and colors', (
    WidgetTester tester,
  ) async {
    const backgroundColor = Color(0xFFC96F4A);
    const foregroundColor = Color(0xFFF7F3E8);

    await tester.pumpWidget(
      buildTestApp(
        const CircularIconButton(
          icon: Icons.favorite_rounded,
          onPressed: _noop,
          size: 56,
          color: backgroundColor,
          iconColor: foregroundColor,
        ),
      ),
    );

    final icon = tester.widget<Icon>(find.byIcon(Icons.favorite_rounded));
    final material = tester.widget<Material>(
      find.descendant(
        of: find.byType(CircularIconButton),
        matching: find.byWidgetPredicate(
          (widget) => widget is Material && widget.shape is CircleBorder,
        ),
      ),
    );

    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is SizedBox && widget.width == 56 && widget.height == 56,
      ),
      findsOneWidget,
    );
    expect(icon.size, closeTo(22.17, 0.01));
    expect(icon.color, foregroundColor);
    expect(material.color, backgroundColor);
  });

  testWidgets('calls onPressed when tapped', (WidgetTester tester) async {
    var tapCount = 0;

    await tester.pumpWidget(
      buildTestApp(
        CircularIconButton(
          icon: Icons.arrow_forward_rounded,
          onPressed: () => tapCount += 1,
        ),
      ),
    );

    await tester.tap(find.byType(CircularIconButton));
    await tester.pump();

    expect(tapCount, 1);
  });
}

void _noop() {}
