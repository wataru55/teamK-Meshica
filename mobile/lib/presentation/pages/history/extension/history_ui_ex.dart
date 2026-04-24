import 'package:flutter/material.dart';
import 'package:meshica_mobile_app/domain/model/history_summary.dart';
import 'package:meshica_mobile_app/i18n/strings.g.dart';
import 'package:meshica_mobile_app/presentation/pages/history/ui/components/history_cell.dart';

extension HistorySummaryUIEx on HistorySummary {
  /// DomainModel を履歴セル描画用の表示モデルへ変換します。
  HistoryCellItem toHistoryCellItem({DateTime? now}) {
    final localPartyCreatedAt = partyCreatedAt.toLocal();
    final localNow = (now ?? DateTime.now()).toLocal();

    return HistoryCellItem(
      partyId: partyId,
      monthLabel: '${localPartyCreatedAt.month}月',
      dayLabel: localPartyCreatedAt.day.toString().padLeft(2, '0'),
      lastMessageContent: lastMessage?.content ?? t.history.noMessage,
      lastMessageTimestampLabel: lastMessage == null
          ? null
          : _formatLastMessageTimestamp(
              sentAt: lastMessage!.sentAt,
              now: localNow,
            ),
    );
  }
}

String _formatLastMessageTimestamp({
  required DateTime sentAt,
  required DateTime now,
}) {
  final localSentAt = sentAt.toLocal();

  if (DateUtils.isSameDay(localSentAt, now)) {
    return t.history.today;
  }

  if (DateUtils.isSameDay(localSentAt, now.subtract(const Duration(days: 1)))) {
    return t.history.yesterday;
  }

  return '${localSentAt.month}月${localSentAt.day}日';
}
