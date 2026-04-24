import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/core/theme/app_theme.dart';
import 'package:meshica_mobile_app/presentation/components/profile_image_icon.dart';
import 'package:meshica_mobile_app/presentation/pages/chat/ui/components/chat_message_list.dart';

void main() {
  const incomingSenderImageUrl = 'https://example.com/avatar.png';

  Widget buildTestApp(Widget child) {
    return MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(
        body: Center(child: SizedBox(width: 320, child: child)),
      ),
    );
  }

  group('正常系', () {
    testWidgets('送信者画像押下時にコールバックを呼び出す', (
      WidgetTester tester,
    ) async {
      var tapCount = 0;

      await tester.pumpWidget(
        buildTestApp(
          ChatMessageList(
            incomingSenderImageUrl: incomingSenderImageUrl,
            onIncomingSenderPressed: () => tapCount += 1,
          ),
        ),
      );

      expect(find.byType(ProfileImageIcon), findsOneWidget);

      await tester.tap(find.byType(ProfileImageIcon));
      await tester.pump();

      expect(tapCount, 1);
    });
  });

  group('異常系', () {
    testWidgets('コールバック未指定でも送信者画像を表示する', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(
          const ChatMessageList(incomingSenderImageUrl: incomingSenderImageUrl),
        ),
      );

      expect(find.byType(ProfileImageIcon), findsOneWidget);
    });

    testWidgets('送信者画像が未設定でもフォールバックを表示する', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(buildTestApp(const ChatMessageList()));

      expect(find.byType(ProfileImageIcon), findsOneWidget);
      expect(find.byIcon(Icons.person_rounded), findsOneWidget);
    });
  });
}
