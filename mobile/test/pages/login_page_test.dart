import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:meshica_mobile_app/core/config/app_config.dart';
import 'package:meshica_mobile_app/main_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('mock build ではログイン画面から shell route へ進める', (
    tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: MainApp()));
    await tester.pumpAndSettle();

    if (!AppConfig.isMock) {
      expect(find.text('モックでログイン'), findsNothing);
      return;
    }

    expect(find.text('モックでログイン'), findsOneWidget);

    await tester.tap(find.text('モックでログイン'));
    await tester.pumpAndSettle();

    expect(find.byType(BottomNavigationBar), findsOneWidget);
    expect(find.text('マッチング画面へ'), findsOneWidget);
  });
}
