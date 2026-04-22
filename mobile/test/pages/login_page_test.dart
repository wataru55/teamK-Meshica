import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/i18n/strings.g.dart';
import 'package:meshica_mobile_app/main_app.dart';

import '../test_i18n.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('有効なメールアドレス入力後に shell route へ進める', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildLocalizedTestApp(
        child: const MainApp(),
        addMaterialApp: false,
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextField).first,
      'test@cyberagent.email',
    );
    await tester.tap(find.text(t.common.next));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(BottomNavigationBar), findsOneWidget);
    expect(find.text(t.home.heroTitle), findsOneWidget);
  });
}
