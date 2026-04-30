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
  });
}
