import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/presentation/pages/login/state/login_page_state.dart';
import 'package:meshica_mobile_app/presentation/pages/login/ui/components/login_email_field.dart';

import '../../../../../test_i18n.dart';

void main() {
  group('正常系', () {
    testWidgets('compact表示では入力欄の余白とアイコン制約が高さに追従する', (
      tester,
    ) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        buildLocalizedTestApp(
          child: Scaffold(
            body: LoginEmailField(
              controller: controller,
              pageState: const LoginPageState(),
              height: 58,
              onChanged: (_) {},
              onSubmitted: (_) {},
            ),
          ),
        ),
      );

      await tester.enterText(
        find.byType(TextField),
        'very.long.email.address.for.login@cyberagent.co.jp',
      );
      await tester.pump();

      final inputDecorator = tester.widget<InputDecorator>(
        find.byType(InputDecorator),
      );
      final decoration = inputDecorator.decoration;
      final textField = tester.widget<TextField>(find.byType(TextField));

      expect(tester.getSize(find.byType(InputDecorator)).height, 58);
      expect(textField.cursorHeight, closeTo(16.31, 0.01));
      expect(
        decoration.contentPadding,
        const EdgeInsets.only(top: 18.125, right: 21.75, bottom: 18.125),
      );
      expect(decoration.prefixIconConstraints?.minHeight, 58);
      expect(decoration.prefixIconConstraints?.minWidth, closeTo(50.75, 0.01));
    });
  });
}
