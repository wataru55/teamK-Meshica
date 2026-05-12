import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/core/theme/app_theme.dart';
import 'package:meshica_mobile_app/presentation/pages/chat/ui/components/chat_bottom_area.dart';

void main() {
  Widget buildTestApp(Widget child) {
    return MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(
        body: Align(
          alignment: Alignment.bottomCenter,
          child: SizedBox(width: 360, child: child),
        ),
      ),
    );
  }

  group('正常系', () {
    testWidgets('メッセージ入力欄は複数行入力として表示する', (
      WidgetTester tester,
    ) async {
      final controller = TextEditingController();
      final focusNode = FocusNode();

      addTearDown(() {
        controller.dispose();
        focusNode.dispose();
      });

      await tester.pumpWidget(
        buildTestApp(
          ChatBottomArea(
            controller: controller,
            focusNode: focusNode,
            messageHintText: 'メッセージを入力',
            restaurantRecommendationLabel: 'お店をもう一度提案',
            topicRecommendationLabel: '話題をもう一度提案',
            onAddPressed: () {},
            onSendPressed: () {},
            onRestaurantRecommendationPressed: () {},
            onTopicRecommendationPressed: () {},
          ),
        ),
      );

      final field = tester.widget<EditableText>(find.byType(EditableText));

      expect(field.keyboardType, TextInputType.multiline);
      expect(field.textInputAction, TextInputAction.newline);
      expect(field.minLines, 1);
      expect(field.maxLines, 4);
    });

    testWidgets('画像添付未実装の通常時は追加ボタンを表示しない', (
      WidgetTester tester,
    ) async {
      final controller = TextEditingController();
      final focusNode = FocusNode();

      addTearDown(() {
        controller.dispose();
        focusNode.dispose();
      });

      await tester.pumpWidget(
        buildTestApp(
          ChatBottomArea(
            controller: controller,
            focusNode: focusNode,
            messageHintText: 'メッセージを入力',
            restaurantRecommendationLabel: 'お店をもう一度提案',
            topicRecommendationLabel: '話題をもう一度提案',
            onAddPressed: () {},
            onSendPressed: () {},
            onRestaurantRecommendationPressed: () {},
            onTopicRecommendationPressed: () {},
          ),
        ),
      );

      expect(find.byIcon(Icons.add_rounded), findsNothing);
      expect(find.byIcon(Icons.keyboard_arrow_down_rounded), findsNothing);
      expect(find.byIcon(Icons.send_rounded), findsOneWidget);
    });
  });
}
