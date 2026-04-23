import 'package:freezed_annotation/freezed_annotation.dart';

part 'history_summary.freezed.dart';

/// 履歴画面で扱うグループチャット履歴の正規モデルです。
@freezed
abstract class HistorySummary with _$HistorySummary {
  const HistorySummary._();

  /// [partyId] はチャット遷移に使う party 識別子です。
  ///
  /// [partyCreatedAt] は Unix milliseconds から変換した UTC の party 作成日時です。
  /// [lastMessage] は最新メッセージが存在する場合だけ保持します。
  /// 表示用の月日や `今日` / `昨日` などの文字列整形は持ち込みません。
  const factory HistorySummary({
    required String partyId,
    required DateTime partyCreatedAt,
    HistoryLastMessage? lastMessage,
  }) = _HistorySummary;
}

/// 履歴一覧に表示する最新メッセージ情報です。
@freezed
abstract class HistoryLastMessage with _$HistoryLastMessage {
  const HistoryLastMessage._();

  /// [content] はメッセージ本文、[sentAt] は UTC の送信日時です。
  const factory HistoryLastMessage({
    required String content,
    required DateTime sentAt,
  }) = _HistoryLastMessage;
}
