import 'package:meshica_mobile_app/domain/model/overall_matching_status.dart';
import 'package:meshica_mobile_app/domain/repository_interface/overall_matching_status_repository.dart';

/// サービス全体の待機人数集計を取得する use case です。
final class FetchOverallMatchingStatusUseCase {
  const FetchOverallMatchingStatusUseCase(this._repository);

  final OverallMatchingStatusRepository _repository;

  /// ホーム画面に必要な全体集計値を購読します。
  Stream<OverallMatchingStatus> execute() {
    return _repository.watchOverallMatchingStatus();
  }
}
