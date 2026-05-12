import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/domain/model/history_summary.dart';
import 'package:meshica_mobile_app/i18n/strings.g.dart';
import 'package:meshica_mobile_app/presentation/pages/history/extension/history_ui_ex.dart';

void main() {
  LocaleSettings.setLocale(AppLocale.ja);

  group('正常系', () {
    test('当日の結成日は今日と日付で表示モデルへ変換する', () {
      final summary = HistorySummary(
        partyId: 'party-1',
        partyCreatedAt: DateTime(2026, 4, 23, 12),
        lastMessage: HistoryLastMessage(
          content: 'こんにちは',
          sentAt: DateTime(2026, 4, 23, 9),
        ),
      );

      final item = summary.toHistoryCellItem(now: DateTime(2026, 4, 23, 20));

      expect(item.monthLabel, '今日');
      expect(item.dayLabel, '23');
      expect(item.lastMessageContent, 'こんにちは');
      expect(item.isToday, isTrue);
    });

    test('当日ではない結成日は月日で表示モデルへ変換する', () {
      final summary = HistorySummary(
        partyId: 'party-1',
        partyCreatedAt: DateTime(2026, 4, 23, 12),
        lastMessage: HistoryLastMessage(
          content: 'こんにちは',
          sentAt: DateTime(2026, 4, 23, 9),
        ),
      );

      final item = summary.toHistoryCellItem(now: DateTime(2026, 4, 24, 8));

      expect(item.monthLabel, '4月');
      expect(item.dayLabel, '23');
      expect(item.isToday, isFalse);
    });

    test('結成日の1桁の日は0埋めする', () {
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
    });

    test('lastMessage未設定時は案内文言を表示する', () {
      final summary = HistorySummary(
        partyId: 'party-1',
        partyCreatedAt: DateTime(2026, 4, 23, 12),
      );

      final item = summary.toHistoryCellItem(now: DateTime(2026, 4, 24, 8));

      expect(item.lastMessageContent, t.history.noMessage);
    });
  });
}
