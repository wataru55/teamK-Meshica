import 'package:freezed_annotation/freezed_annotation.dart';

part 'overall_matching_status.freezed.dart';

/// サービス全体のマッチメイキング集計値です。
@freezed
abstract class OverallMatchingStatus with _$OverallMatchingStatus {
  const OverallMatchingStatus._();

  /// MVP では全体の待機人数と最終更新時刻のみを保持します。
  const factory OverallMatchingStatus({
    required int waitingUserCount,
    required DateTime lastUpdatedAt,
  }) = _OverallMatchingStatus;
}
