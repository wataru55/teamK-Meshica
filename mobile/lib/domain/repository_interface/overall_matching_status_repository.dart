import 'package:meshica_mobile_app/domain/model/overall_matching_status.dart';

/// サービス全体のマッチング集計値を返す domain 契約です。
abstract interface class OverallMatchingStatusRepository {
  /// 待機人数などの集計値を購読します。
  Stream<OverallMatchingStatus> watchOverallMatchingStatus();
}
