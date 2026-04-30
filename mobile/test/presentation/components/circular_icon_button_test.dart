import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/core/theme/app_color_tokens.dart';
import 'package:meshica_mobile_app/core/theme/app_theme.dart';
import 'package:meshica_mobile_app/presentation/components/circular_icon_badge.dart';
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
    final backgroundColor = AppColorTokens.light.accent;
    final foregroundColor = AppColorTokens.light.onBrandPrimary;

    await tester.pumpWidget(
      buildTestApp(
        CircularIconButton(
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

  testWidgets('does not call onPressed when disabled explicitly', (
    WidgetTester tester,
  ) async {
    final semantics = tester.ensureSemantics();
    var tapCount = 0;

    await tester.pumpWidget(
      buildTestApp(
        CircularIconButton(
          icon: Icons.arrow_forward_rounded,
          onPressed: () => tapCount += 1,
          enabled: false,
        ),
      ),
    );

    await tester.tap(find.byType(CircularIconButton));
    await tester.pump();

    expect(tapCount, 0);
    expect(
      tester
          .getSemantics(find.byType(CircularIconButton))
          .flagsCollection
          .isEnabled,
      Tristate.isFalse,
    );

    semantics.dispose();
  });

  testWidgets('keeps enabled colors when disabled style is preserved', (
    WidgetTester tester,
  ) async {
    final semantics = tester.ensureSemantics();
    var tapCount = 0;

    await tester.pumpWidget(
      buildTestApp(
        CircularIconButton(
          icon: Icons.arrow_forward_rounded,
          onPressed: () => tapCount += 1,
          enabled: false,
          keepEnabledStyle: true,
        ),
      ),
    );

    await tester.tap(find.byType(CircularIconButton));
    await tester.pump();

    final material = tester.widget<Material>(
      find.descendant(
        of: find.byType(CircularIconButton),
        matching: find.byWidgetPredicate(
          (widget) => widget is Material && widget.shape is CircleBorder,
        ),
      ),
    );
    final icon = tester.widget<Icon>(find.byIcon(Icons.arrow_forward_rounded));

    expect(tapCount, 0);
    expect(
      tester
          .getSemantics(find.byType(CircularIconButton))
          .flagsCollection
          .isEnabled,
      Tristate.isFalse,
    );
    expect(material.color, AppColorTokens.light.brandPrimary);
    expect(icon.color, AppColorTokens.light.onBrandPrimary);

    semantics.dispose();
  });

  testWidgets('treats a missing callback as disabled', (
    WidgetTester tester,
  ) async {
    final semantics = tester.ensureSemantics();

    await tester.pumpWidget(
      buildTestApp(
        const CircularIconButton(
          icon: Icons.arrow_forward_rounded,
          onPressed: null,
        ),
      ),
    );

    final material = tester.widget<Material>(
      find.descendant(
        of: find.byType(CircularIconButton),
        matching: find.byWidgetPredicate(
          (widget) => widget is Material && widget.shape is CircleBorder,
        ),
      ),
    );
    final icon = tester.widget<Icon>(find.byIcon(Icons.arrow_forward_rounded));

    expect(
      tester
          .getSemantics(find.byType(CircularIconButton))
          .flagsCollection
          .isEnabled,
      Tristate.isFalse,
    );
    expect(
      material.color,
      Color.lerp(
        AppColorTokens.light.brandPrimary,
        AppColorTokens.light.surfaceMuted,
        0.72,
      ),
    );
    expect(
      icon.color,
      Color.lerp(
        AppColorTokens.light.onBrandPrimary,
        AppColorTokens.light.fieldHint,
        0.60,
      ),
    );

    semantics.dispose();
  });

  testWidgets('renders badge without button semantics', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(
        CircularIconBadge(
          icon: Icons.restaurant_rounded,
          size: 54,
          color: AppColorTokens.light.accent,
        ),
      ),
    );

    expect(find.byType(CircularIconBadge), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(CircularIconBadge),
        matching: find.byType(InkWell),
      ),
      findsNothing,
    );
  });
}

void _noop() {}
