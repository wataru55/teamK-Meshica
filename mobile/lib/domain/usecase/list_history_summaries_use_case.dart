import 'package:meshica_mobile_app/domain/model/history_summary.dart';
import 'package:meshica_mobile_app/domain/repository_interface/history_repository.dart';

/// 履歴画面に表示するグループチャット履歴一覧を取得する use case です。
final class ListHistorySummariesUseCase {
  const ListHistorySummariesUseCase(this._repository);

  final HistoryRepository _repository;

  /// backend の返却順を維持した履歴一覧を返します。
  Future<List<HistorySummary>> execute() {
    return _repository.listHistorySummaries();
  }
}
