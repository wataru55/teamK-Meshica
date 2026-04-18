import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/core/theme/app_theme.dart';
import 'package:meshica_mobile_app/presentation/components/app_text_field.dart';

void main() {
  Widget buildTestApp(Widget child) {
    return MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(body: child),
    );
  }

  testWidgets('renders label, hint, helper text, and icons', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(
        const AppTextField(
          label: 'メールアドレス',
          hintText: 'メールアドレスを入力',
          helperText: '社用メールアドレスを入力してください',
          prefixIcon: Icon(Icons.mail_outline_rounded),
          suffixIcon: Icon(Icons.check_circle_outline_rounded),
        ),
      ),
    );

    expect(find.text('メールアドレス'), findsOneWidget);
    expect(find.text('メールアドレスを入力'), findsOneWidget);
    expect(find.text('社用メールアドレスを入力してください'), findsOneWidget);
    expect(find.byIcon(Icons.mail_outline_rounded), findsOneWidget);
    expect(find.byIcon(Icons.check_circle_outline_rounded), findsOneWidget);
  });

  testWidgets(
    'applies the requested height to the field and icon constraints',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestApp(
          const AppTextField(
            hintText: 'メッセージを入力',
            prefixIcon: Icon(Icons.chat_bubble_outline_rounded),
            height: 56,
          ),
        ),
      );

      final inputDecorator = tester.widget<InputDecorator>(
        find.byType(InputDecorator),
      );
      final decoration = inputDecorator.decoration;

      expect(tester.getSize(find.byType(InputDecorator)).height, 56);
      expect(decoration.prefixIconConstraints?.minHeight, 56);
      expect(decoration.prefixIconConstraints?.minWidth, closeTo(45.5, 0.1));
    },
  );

  testWidgets('works with external controller, focus node, and callbacks', (
    WidgetTester tester,
  ) async {
    final controller = TextEditingController();
    final focusNode = FocusNode();
    String? changedValue;
    String? submittedValue;

    addTearDown(() {
      controller.dispose();
      focusNode.dispose();
    });

    await tester.pumpWidget(
      buildTestApp(
        AppTextField(
          hintText: 'メールアドレスを入力',
          controller: controller,
          focusNode: focusNode,
          textInputAction: TextInputAction.done,
          onChanged: (value) => changedValue = value,
          onSubmitted: (value) => submittedValue = value,
        ),
      ),
    );

    focusNode.requestFocus();
    await tester.pump();
    await tester.tap(find.byType(TextFormField));
    await tester.pump();
    await tester.enterText(find.byType(TextFormField), 'team@example.com');

    expect(focusNode.hasFocus, isTrue);
    expect(controller.text, 'team@example.com');
    expect(changedValue, 'team@example.com');

    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();

    expect(submittedValue, 'team@example.com');
  });
}
