import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:meshica_mobile_app/domain/model/chat_message.dart';
import 'package:meshica_mobile_app/presentation/pages/chat/extension/chat_message_ui_ex.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('ja');
  });

  group('正常系', () {
    test('送信時刻ラベルは時分をゼロ埋めで表示する', () {
      final message = ChatMessage(
        messageId: 'message-1',
        partyId: 'party-1',
        senderId: 'user-1',
        content: 'こんにちは',
        sentAt: DateTime(2026, 4, 23, 9, 5),
        lastUpdatedAt: DateTime(2026, 4, 23, 9, 5),
        isMine: true,
      );

      expect(message.sentTimeLabel, '09:05');
    });

    test('OGP情報の有無に応じて表示種別を返す', () {
      final baseMessage = _message();

      expect(baseMessage.contentKind, ChatMessageContentKind.text);
      expect(
        baseMessage
            .copyWith(ogpImageUrl: 'https://example.com/image.png')
            .contentKind,
        ChatMessageContentKind.text,
      );
      expect(
        baseMessage.copyWith(ogpImageDescription: ' Mock Lunch ').contentKind,
        ChatMessageContentKind.ogpTitleLink,
      );
      expect(
        baseMessage
            .copyWith(
              ogpImageUrl: ' https://example.com/image.png ',
              ogpImageDescription: ' Mock Lunch ',
            )
            .contentKind,
        ChatMessageContentKind.ogpCard,
      );
    });

    test('Google Maps URLの遷移先を解決する', () {
      final message = _message(
        content: 'www.google.com/maps/place/mock-lunch',
      );

      expect(
        message.contentLaunchUri,
        Uri.parse('https://www.google.com/maps/place/mock-lunch'),
      );
    });
  });
}

ChatMessage _message({String content = 'こんにちは'}) {
  return ChatMessage(
    messageId: 'message-1',
    partyId: 'party-1',
    senderId: 'user-1',
    content: content,
    sentAt: DateTime(2026, 4, 23, 9, 5),
    lastUpdatedAt: DateTime(2026, 4, 23, 9, 5),
    isMine: true,
  );
}
