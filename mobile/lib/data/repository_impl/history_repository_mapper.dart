import 'package:meshica_mobile_app/data/service/connect/generated/public/interaction/v1/interaction.pb.dart';
import 'package:meshica_mobile_app/data/shared/mapper/unix_milliseconds_mapper.dart';
import 'package:meshica_mobile_app/domain/model/history_summary.dart';

extension HistoryPartySummaryMapper on PartySummary {
  HistorySummary toHistorySummary() {
    return HistorySummary(
      partyId: party.id,
      partyCreatedAt: utcDateTimeFromUnixMilliseconds(
        party.createdAtUnixMs.toInt(),
      ),
      lastMessage: hasLastMessage() ? lastMessage.toHistoryLastMessage() : null,
    );
  }
}

extension HistoryMessageMapper on Message {
  HistoryLastMessage toHistoryLastMessage() {
    return HistoryLastMessage(
      content: content,
      sentAt: utcDateTimeFromUnixMilliseconds(updatedAtUnixMs.toInt()),
    );
  }
}
