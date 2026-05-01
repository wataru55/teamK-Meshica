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
}
