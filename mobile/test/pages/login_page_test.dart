import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/di/mock_overrides.dart';
import 'package:meshica_mobile_app/i18n/strings.g.dart';
import 'package:meshica_mobile_app/main_app.dart';
import 'package:meshica_mobile_app/presentation/components/main_tab_scaffold.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../test_i18n.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('有効なメールアドレス入力後に shell route へ進める', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final overrides = await createMockOverrides();

    await tester.pumpWidget(
      buildLocalizedTestApp(
        child: const MainApp(),
        overrides: overrides,
        addMaterialApp: false,
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextField).first,
      'test@cyberagent.email',
    );
    await tester.pump();
    await tester.tap(find.text(t.login.cta));
    await tester.pump();
    for (var i = 0; i < 4; i += 1) {
      await tester.pump(const Duration(milliseconds: 250));
    }
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(MainTabNavigationBar), findsOneWidget);
    expect(find.text(t.tabs.home), findsOneWidget);
  });
}
