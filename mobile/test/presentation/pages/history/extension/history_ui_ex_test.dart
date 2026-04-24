import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/domain/model/history_summary.dart';
import 'package:meshica_mobile_app/i18n/strings.g.dart';
import 'package:meshica_mobile_app/presentation/pages/history/extension/history_ui_ex.dart';

void main() {
  LocaleSettings.setLocale(AppLocale.ja);

  group('正常系', () {
    test('当日の最新メッセージ日時は今日で表示する', () {
      final summary = HistorySummary(
        partyId: 'party-1',
        partyCreatedAt: DateTime(2026, 4, 23, 12),
        lastMessage: HistoryLastMessage(
          content: 'こんにちは',
          sentAt: DateTime(2026, 4, 23, 9),
        ),
      );

      final item = summary.toHistoryCellItem(now: DateTime(2026, 4, 23, 20));

      expect(item.monthLabel, '4月');
      expect(item.dayLabel, '23');
      expect(item.lastMessageContent, 'こんにちは');
      expect(item.lastMessageTimestampLabel, '今日');
    });

    test('前日の最新メッセージ日時は昨日で表示する', () {
      final summary = HistorySummary(
        partyId: 'party-1',
        partyCreatedAt: DateTime(2026, 4, 23, 12),
        lastMessage: HistoryLastMessage(
          content: 'また行きましょう',
          sentAt: DateTime(2026, 4, 22, 23),
        ),
      );

      final item = summary.toHistoryCellItem(now: DateTime(2026, 4, 23, 8));

      expect(item.lastMessageTimestampLabel, '昨日');
    });

    test('前々日以前の最新メッセージ日時は月日で表示する', () {
      final summary = HistorySummary(
        partyId: 'party-1',
        partyCreatedAt: DateTime(2026, 4, 3, 12),
        lastMessage: HistoryLastMessage(
          content: 'ありがとうございます',
          sentAt: DateTime(2026, 4, 20, 9),
        ),
      );

      final item = summary.toHistoryCellItem(now: DateTime(2026, 4, 23, 8));

      expect(item.dayLabel, '03');
      expect(item.lastMessageTimestampLabel, '4月20日');
    });

    test('lastMessage未設定時は案内文言を表示して日時を出さない', () {
      final summary = HistorySummary(
        partyId: 'party-1',
        partyCreatedAt: DateTime(2026, 4, 23, 12),
      );

      final item = summary.toHistoryCellItem(now: DateTime(2026, 4, 23, 20));

      expect(item.lastMessageContent, t.history.noMessage);
      expect(item.lastMessageTimestampLabel, isNull);
    });
  });
}
