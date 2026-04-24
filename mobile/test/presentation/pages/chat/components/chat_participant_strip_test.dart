import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/core/theme/app_theme.dart';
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
      const participantUserIds = ['user-1', 'user-2', 'user-3'];

      await tester.pumpWidget(
        buildTestApp(
          const ChatParticipantStrip(
            imageUrl: 'https://example.com/avatar.png',
            participantUserIds: participantUserIds,
          ),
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
        buildTestApp(
          const ChatParticipantStrip(
            imageUrl: 'https://example.com/avatar.png',
            participantUserIds: [],
          ),
        ),
      );

      expect(find.byType(ProfileImageIcon), findsNothing);
    });
  });
}
