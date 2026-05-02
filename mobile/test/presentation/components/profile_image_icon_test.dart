import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/core/theme/app_theme.dart';
import 'package:meshica_mobile_app/presentation/components/profile_image_icon.dart';

void main() {
  Widget buildTestApp(Widget child) {
    return MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(body: Center(child: child)),
    );
  }

  testWidgets('renders a circular image with the requested size', (
    WidgetTester tester,
  ) async {
    const imageUrl = 'https://example.com/avatar.png';

    await tester.pumpWidget(
      buildTestApp(const ProfileImageIcon(size: 96, imageUrl: imageUrl)),
    );

    final image = tester.widget<CachedNetworkImage>(
      find.byType(CachedNetworkImage),
    );

    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is SizedBox && widget.width == 96 && widget.height == 96,
      ),
      findsOneWidget,
    );
    expect(find.byType(ClipOval), findsOneWidget);
    expect(image.imageUrl, imageUrl);
  });

  testWidgets('renders fallback icon when imageUrl is omitted', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildTestApp(const ProfileImageIcon(size: 96)));

    expect(find.byIcon(Icons.person_rounded), findsOneWidget);
    expect(find.byType(CachedNetworkImage), findsNothing);
  });

  testWidgets('can render without shadow', (WidgetTester tester) async {
    await tester.pumpWidget(
      buildTestApp(const ProfileImageIcon(size: 96, showShadow: false)),
    );

    final decoratedBox = tester.widget<DecoratedBox>(
      find.descendant(
        of: find.byType(ProfileImageIcon),
        matching: find.byType(DecoratedBox),
      ),
    );
    final decoration = decoratedBox.decoration as BoxDecoration;

    expect(decoration.boxShadow, isNull);
  });

  testWidgets('uses custom frame color when provided', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(
        const ProfileImageIcon(size: 96, frameColor: Color(0xFFFFFFFF)),
      ),
    );

    final decoratedBox = tester.widget<DecoratedBox>(
      find.descendant(
        of: find.byType(ProfileImageIcon),
        matching: find.byType(DecoratedBox),
      ),
    );
    final decoration = decoratedBox.decoration as BoxDecoration;

    expect(decoration.border, isA<Border>());
    expect((decoration.border! as Border).top.color, const Color(0xFFFFFFFF));
  });
}
