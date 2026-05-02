import 'package:cached_network_image/cached_network_image.dart';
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
    testWidgets('自分以外の参加者IDの件数ぶんプロフィール画像を表示する', (
      WidgetTester tester,
    ) async {
      const participants = [
        ChatParticipant(userId: 'user-1', name: 'Taro'),
        ChatParticipant(userId: 'user-2', name: 'Hanako'),
        ChatParticipant(userId: 'user-3', name: 'Jiro'),
      ];

      await tester.pumpWidget(
        buildTestApp(
          const ChatParticipantStrip(
            participants: participants,
            currentUserId: 'user-1',
          ),
        ),
      );

      expect(find.byType(ProfileImageIcon), findsNWidgets(2));
      expect(
        tester.getSize(find.byType(ProfileImageIcon).first).width,
        greaterThan(36),
      );
    });

    testWidgets('初期表示ではプロフィール画像を重ねて表示する', (
      WidgetTester tester,
    ) async {
      const participants = [
        ChatParticipant(userId: 'user-1', name: 'Taro'),
        ChatParticipant(userId: 'user-2', name: 'Hanako'),
        ChatParticipant(userId: 'user-3', name: 'Jiro'),
        ChatParticipant(userId: 'user-4', name: 'Saburo'),
      ];

      await tester.pumpWidget(
        buildTestApp(
          const ChatParticipantStrip(
            participants: participants,
            currentUserId: 'user-1',
          ),
        ),
      );

      final avatarWidth = tester
          .getSize(find.byType(ProfileImageIcon).first)
          .width;
      final lefts = _sortedAvatarLefts(tester);

      expect(lefts[1] - lefts[0], lessThan(avatarWidth));
      expect(lefts[2] - lefts[1], lessThan(avatarWidth));
    });

    testWidgets('重なり表示では先頭側の参加者アイコンを上に描画する', (
      WidgetTester tester,
    ) async {
      const participants = [
        ChatParticipant(userId: 'user-1', name: 'Taro'),
        ChatParticipant(
          userId: 'user-2',
          name: 'Hanako',
          avatarImageUrl: 'https://example.com/hanako.png',
        ),
        ChatParticipant(
          userId: 'user-3',
          name: 'Jiro',
          avatarImageUrl: 'https://example.com/jiro.png',
        ),
        ChatParticipant(
          userId: 'user-4',
          name: 'Saburo',
          avatarImageUrl: 'https://example.com/saburo.png',
        ),
      ];

      await tester.pumpWidget(
        buildTestApp(
          const ChatParticipantStrip(
            participants: participants,
            currentUserId: 'user-1',
          ),
        ),
      );

      final imageUrls = tester
          .widgetList<CachedNetworkImage>(find.byType(CachedNetworkImage))
          .map((widget) => widget.imageUrl)
          .toList();

      expect(imageUrls, [
        'https://example.com/saburo.png',
        'https://example.com/jiro.png',
        'https://example.com/hanako.png',
      ]);
    });

    testWidgets('タップするとプロフィール画像を重ならない横並びへ展開する', (
      WidgetTester tester,
    ) async {
      const participants = [
        ChatParticipant(userId: 'user-1', name: 'Taro'),
        ChatParticipant(userId: 'user-2', name: 'Hanako'),
        ChatParticipant(userId: 'user-3', name: 'Jiro'),
        ChatParticipant(userId: 'user-4', name: 'Saburo'),
      ];

      await tester.pumpWidget(
        buildTestApp(
          const ChatParticipantStrip(
            participants: participants,
            currentUserId: 'user-1',
          ),
        ),
      );

      await tester.tap(find.byType(ProfileImageIcon).last);
      await tester.pumpAndSettle();

      final avatarWidth = tester
          .getSize(find.byType(ProfileImageIcon).first)
          .width;
      final lefts = _sortedAvatarLefts(tester);

      expect(lefts[1] - lefts[0], greaterThanOrEqualTo(avatarWidth));
      expect(lefts[2] - lefts[1], greaterThanOrEqualTo(avatarWidth));
    });
  });

  group('異常系', () {
    testWidgets('参加者IDが空のときはプロフィール画像を表示しない', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(
          const ChatParticipantStrip(
            participants: [],
            currentUserId: 'user-1',
          ),
        ),
      );

      expect(find.byType(ProfileImageIcon), findsNothing);
    });

    testWidgets('参加者IDが自分だけのときはプロフィール画像を表示しない', (
      WidgetTester tester,
    ) async {
      const participants = [
        ChatParticipant(userId: 'user-1', name: 'Taro'),
      ];

      await tester.pumpWidget(
        buildTestApp(
          const ChatParticipantStrip(
            participants: participants,
            currentUserId: 'user-1',
          ),
        ),
      );

      expect(find.byType(ProfileImageIcon), findsNothing);
    });
  });
}

List<double> _sortedAvatarLefts(WidgetTester tester) {
  final lefts = List<double>.generate(
    find.byType(ProfileImageIcon).evaluate().length,
    (index) => tester.getTopLeft(find.byType(ProfileImageIcon).at(index)).dx,
  );
  lefts.sort();
  return lefts;
}
