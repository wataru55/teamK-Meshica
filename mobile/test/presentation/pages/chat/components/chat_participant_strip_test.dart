import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/core/theme/app_theme.dart';
import 'package:meshica_mobile_app/domain/model/chat_participant.dart';
import 'package:meshica_mobile_app/presentation/components/profile_image_icon.dart';
import 'package:meshica_mobile_app/presentation/pages/chat/ui/components/chat_participant_strip.dart';

void main() {
  Widget buildTestApp(Widget child) {
    return MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(
        body: Center(child: SizedBox(width: 320, child: child)),
      ),
    );
  }

  group('正常系', () {
    testWidgets('渡された参加者IDの件数ぶんプロフィール画像を表示する', (
      WidgetTester tester,
    ) async {
      const participants = [
        ChatParticipant(userId: 'user-1', name: 'Taro'),
        ChatParticipant(userId: 'user-2', name: 'Hanako'),
        ChatParticipant(userId: 'user-3', name: 'Jiro'),
      ];

      await tester.pumpWidget(
        buildTestApp(
          const ChatParticipantStrip(participants: participants),
        ),
      );

      expect(find.byType(ProfileImageIcon), findsNWidgets(3));
    });
  });

  group('異常系', () {
    testWidgets('参加者IDが空のときはプロフィール画像を表示しない', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(const ChatParticipantStrip(participants: [])),
      );

      expect(find.byType(ProfileImageIcon), findsNothing);
    });
  });
}
