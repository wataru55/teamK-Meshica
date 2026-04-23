import 'package:meshica_mobile_app/domain/model/history_summary.dart';

/// 履歴一覧取得の domain 契約です。
abstract interface class HistoryRepository {
  /// 履歴一覧を backend の返却順を維持したまま返します。
  ///
  /// generated protobuf 型の変換や `DateTime` から UI 表示用の文字列へ
  /// 整形する責務は含めません。
  Future<List<HistorySummary>> listHistorySummaries();
}
