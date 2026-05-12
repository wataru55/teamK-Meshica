import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:meshica_mobile_app/core/theme/app_color_tokens.dart';
import 'package:meshica_mobile_app/domain/model/chat_message.dart';
import 'package:meshica_mobile_app/domain/model/chat_participant.dart';
import 'package:meshica_mobile_app/presentation/components/profile_image_icon.dart';
import 'package:meshica_mobile_app/presentation/pages/chat/ui/components/chat_message_list.dart';

import '../../../../test_i18n.dart';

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
  const participantsWithoutImageByUserId = <String, ChatParticipant>{
    'user-2': ChatParticipant(userId: 'user-2', name: 'Hanako'),
  };

  Widget buildTestApp(Widget child) {
    return buildLocalizedTestApp(
      child: Scaffold(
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

    testWidgets('botメッセージは固定プロフィールとaccent吹き出しで左側に表示する', (
      WidgetTester tester,
    ) async {
      final botMessages = [
        messages.first.copyWith(
          messageId: 'bot-message',
          senderId: 'user-1',
          isBot: true,
          isMine: true,
          content: 'おすすめのお店を探しています。',
        ),
      ];
      final tappedUserIds = <String>[];

      await tester.pumpWidget(
        buildTestApp(
          ChatMessageList(
            messages: botMessages,
            participantsByUserId: participantsByUserId,
            scrollController: ScrollController(),
            onParticipantPressed: tappedUserIds.add,
          ),
        ),
      );

      expect(find.text('mechicaちゃん'), findsOneWidget);
      expect(_findBotAssetImage(), findsOneWidget);

      await tester.tap(_findBotAssetImage());
      await tester.pump();

      expect(tappedUserIds, isEmpty);
      expect(_findAccentDecoratedBox(), findsOneWidget);

      final text = tester.widget<SelectableText>(
        _findSelectableText('おすすめのお店を探しています。'),
      );
      expect(text.style?.color, AppColorTokens.light.onAccent);
    });

    testWidgets('OGP画像と説明文があるメッセージはカード表示でcontent URLを開く', (
      WidgetTester tester,
    ) async {
      final openedUrls = <Uri>[];
      final ogpMessages = [
        messages.first.copyWith(
          content: 'https://www.google.com/maps/place/mock-lunch',
          ogpImageUrl: 'https://example.com/lunch.png',
          ogpImageDescription: 'Mock Lunch',
        ),
      ];

      await tester.pumpWidget(
        buildTestApp(
          ChatMessageList(
            messages: ogpMessages,
            participantsByUserId: participantsWithoutImageByUserId,
            scrollController: ScrollController(),
            onUrlPressed: openedUrls.add,
          ),
        ),
      );

      expect(find.byType(CachedNetworkImage), findsOneWidget);
      expect(find.text('Mock Lunch'), findsOneWidget);
      expect(
        _findSelectableText('https://www.google.com/maps/place/mock-lunch'),
        findsNothing,
      );

      await tester.tap(find.text('Mock Lunch'));
      await tester.pump();

      expect(openedUrls, [
        Uri.parse('https://www.google.com/maps/place/mock-lunch'),
      ]);
    });

    testWidgets('OGP説明文だけがあるメッセージは店名リンクとしてcontent URLを開く', (
      WidgetTester tester,
    ) async {
      final openedUrls = <Uri>[];
      final ogpMessages = [
        messages.first.copyWith(
          content: 'https://www.google.com/maps/place/mock-lunch',
          ogpImageDescription: 'Mock Lunch',
        ),
      ];

      await tester.pumpWidget(
        buildTestApp(
          ChatMessageList(
            messages: ogpMessages,
            participantsByUserId: participantsWithoutImageByUserId,
            scrollController: ScrollController(),
            onUrlPressed: openedUrls.add,
          ),
        ),
      );

      expect(find.byType(CachedNetworkImage), findsNothing);
      expect(find.text('Mock Lunch'), findsOneWidget);

      await tester.tap(find.text('Mock Lunch'));
      await tester.pump();

      expect(openedUrls, [
        Uri.parse('https://www.google.com/maps/place/mock-lunch'),
      ]);
    });

    testWidgets('OGP画像だけがあるメッセージは通常URL吹き出しへfallbackする', (
      WidgetTester tester,
    ) async {
      const url = 'https://www.google.com/maps/place/mock-lunch';
      final ogpMessages = [
        messages.first.copyWith(
          content: url,
          ogpImageUrl: 'https://example.com/lunch.png',
        ),
      ];

      await tester.pumpWidget(
        buildTestApp(
          ChatMessageList(
            messages: ogpMessages,
            participantsByUserId: participantsWithoutImageByUserId,
            scrollController: ScrollController(),
          ),
        ),
      );

      expect(find.byType(CachedNetworkImage), findsNothing);
      expect(_findSelectableText(url), findsOneWidget);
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

Finder _findBotAssetImage() {
  return find.byWidgetPredicate((widget) {
    if (widget is! Image || widget.image is! AssetImage) {
      return false;
    }

    return (widget.image as AssetImage).assetName == 'assets/images/bot.png';
  });
}

Finder _findAccentDecoratedBox() {
  return find.byWidgetPredicate((widget) {
    if (widget is! DecoratedBox || widget.decoration is! BoxDecoration) {
      return false;
    }

    return (widget.decoration as BoxDecoration).color ==
        AppColorTokens.light.accent;
  });
}
