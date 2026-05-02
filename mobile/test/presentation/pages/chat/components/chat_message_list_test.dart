import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:meshica_mobile_app/core/theme/app_theme.dart';
import 'package:meshica_mobile_app/domain/model/chat_message.dart';
import 'package:meshica_mobile_app/domain/model/chat_participant.dart';
import 'package:meshica_mobile_app/presentation/components/profile_image_icon.dart';
import 'package:meshica_mobile_app/presentation/pages/chat/ui/components/chat_message_list.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('ja');
  });

  const incomingSenderImageUrl = 'https://example.com/avatar.png';
  final messages = <ChatMessage>[
    ChatMessage(
      messageId: 'message-1',
      partyId: 'party-1',
      senderId: 'user-2',
      content: 'よろしくお願いします！',
      sentAt: DateTime(2026, 4, 24, 12),
      lastUpdatedAt: DateTime(2026, 4, 24, 12),
      isMine: false,
    ),
    ChatMessage(
      messageId: 'message-2',
      partyId: 'party-1',
      senderId: 'user-1',
      content: 'こちらこそ！',
      sentAt: DateTime(2026, 4, 24, 12, 1),
      lastUpdatedAt: DateTime(2026, 4, 24, 12, 1),
      isMine: true,
    ),
  ];
  const participantsByUserId = <String, ChatParticipant>{
    'user-1': ChatParticipant(userId: 'user-1', name: 'Taro'),
    'user-2': ChatParticipant(
      userId: 'user-2',
      name: 'Hanako',
      avatarImageUrl: incomingSenderImageUrl,
    ),
  };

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
            messages: messages,
            participantsByUserId: participantsByUserId,
            scrollController: ScrollController(),
            onParticipantPressed: (_) => tapCount += 1,
          ),
        ),
      );

      expect(find.byType(ProfileImageIcon), findsOneWidget);

      await tester.tap(find.byType(ProfileImageIcon));
      await tester.pump();

      expect(tapCount, 1);
    });

    testWidgets('送信時刻を吹き出しの左右に表示する', (WidgetTester tester) async {
      await tester.pumpWidget(
        buildTestApp(
          ChatMessageList(
            messages: messages,
            participantsByUserId: participantsByUserId,
            scrollController: ScrollController(),
          ),
        ),
      );

      expect(find.text('12:00'), findsOneWidget);
      expect(find.text('12:01'), findsOneWidget);

      expect(
        tester.getTopLeft(find.text('12:00')).dx,
        greaterThan(tester.getTopRight(_findSelectableText('よろしくお願いします！')).dx),
      );
      expect(
        tester.getTopRight(find.text('12:01')).dx,
        lessThan(tester.getTopLeft(_findSelectableText('こちらこそ！')).dx),
      );
    });

    testWidgets('一覧ドラッグではキーボードを閉じない設定にする', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(
          ChatMessageList(
            messages: messages,
            participantsByUserId: participantsByUserId,
            scrollController: ScrollController(),
          ),
        ),
      );

      final listView = tester.widget<ListView>(find.byType(ListView));

      expect(
        listView.keyboardDismissBehavior,
        ScrollViewKeyboardDismissBehavior.manual,
      );
    });

    testWidgets('送信者名を吹き出し外かつ本文の上に時刻と同じサイズで表示する', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(
          ChatMessageList(
            messages: messages,
            participantsByUserId: participantsByUserId,
            scrollController: ScrollController(),
          ),
        ),
      );

      expect(find.text('Hanako'), findsOneWidget);
      expect(find.text('Taro'), findsNothing);
      expect(
        find.ancestor(
          of: find.text('Hanako'),
          matching: find.byType(DecoratedBox),
        ),
        findsNothing,
      );

      final nameText = tester.widget<Text>(find.text('Hanako'));
      final timeText = tester.widget<Text>(find.text('12:00'));
      final nameColor = nameText.style?.color;
      final timeColor = timeText.style?.color;

      expect(nameText.style?.fontSize, timeText.style?.fontSize);
      expect(nameColor, isNotNull);
      expect(timeColor, isNotNull);
      expect(
        nameColor!.computeLuminance(),
        lessThan(timeColor!.computeLuminance()),
      );
      expect(
        tester.getBottomLeft(find.text('Hanako')).dy,
        lessThanOrEqualTo(
          tester.getTopLeft(_findSelectableText('よろしくお願いします！')).dy,
        ),
      );
    });
  });

  group('異常系', () {
    testWidgets('コールバック未指定でも送信者画像を表示する', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(
          ChatMessageList(
            messages: messages,
            participantsByUserId: participantsByUserId,
            scrollController: ScrollController(),
          ),
        ),
      );

      expect(find.byType(ProfileImageIcon), findsOneWidget);
    });

    testWidgets('送信者画像が未設定でもフォールバックを表示する', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        buildTestApp(
          ChatMessageList(
            messages: messages,
            participantsByUserId: const <String, ChatParticipant>{},
            scrollController: ScrollController(),
          ),
        ),
      );

      expect(find.byType(ProfileImageIcon), findsOneWidget);
      expect(find.byIcon(Icons.person_rounded), findsOneWidget);
    });
  });
}

Finder _findSelectableText(String text) {
  return find.byWidgetPredicate(
    (widget) =>
        widget is SelectableText &&
        (widget.data == text || widget.textSpan?.toPlainText() == text),
  );
}
