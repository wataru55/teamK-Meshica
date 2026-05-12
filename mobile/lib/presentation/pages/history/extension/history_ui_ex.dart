import 'package:meshica_mobile_app/domain/model/history_summary.dart';
import 'package:meshica_mobile_app/i18n/strings.g.dart';
import 'package:meshica_mobile_app/presentation/pages/history/ui/components/history_cell.dart';

extension HistorySummaryUIEx on HistorySummary {
  /// DomainModel を履歴セル描画用の表示モデルへ変換します。
  HistoryCellItem toHistoryCellItem({DateTime? now}) {
    final localPartyCreatedAt = partyCreatedAt.toLocal();
    final localNow = (now ?? DateTime.now()).toLocal();
    final isToday =
        localPartyCreatedAt.year == localNow.year &&
        localPartyCreatedAt.month == localNow.month &&
        localPartyCreatedAt.day == localNow.day;

    return HistoryCellItem(
      partyId: partyId,
      monthLabel: isToday ? t.history.today : '${localPartyCreatedAt.month}月',
      dayLabel: localPartyCreatedAt.day.toString().padLeft(2, '0'),
      lastMessageContent: lastMessage?.content ?? t.history.noMessage,
      isToday: isToday,
    );
  }
}
