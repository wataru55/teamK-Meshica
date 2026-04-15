import 'package:flutter_test/flutter_test.dart';

import 'package:meshica_mobile_app/main.dart';

void main() {
  testWidgets('Hello World is displayed', (WidgetTester tester) async {
    await tester.pumpWidget(const MainApp());

    expect(find.text('Hello World!'), findsOneWidget);
  });
}
