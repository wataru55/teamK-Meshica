import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/data/service/connect/generated/public/matchmaking/v1/matchmaking.pb.dart'
    as matchmaking_pb;
import 'package:meshica_mobile_app/domain/model/overall_matching_status.dart';

/// proto の待機人数レスポンスを domain model へ変換します。
extension SubscribeWaitingUserCountResponseMapper
    on matchmaking_pb.SubscribeWaitingUserCountResponse {
  OverallMatchingStatus toOverallMatchingStatus() {
    if (!hasWaitingUserCount()) {
      throw const ValidationException(
        message:
            'SubscribeWaitingUserCountResponse.waitingUserCount must be set',
      );
    }

    if (!hasCountedAt()) {
      throw const ValidationException(
        message: 'SubscribeWaitingUserCountResponse.countedAt must be set',
      );
    }

    return OverallMatchingStatus(
      waitingUserCount: waitingUserCount,
      lastUpdatedAt: DateTime.fromMicrosecondsSinceEpoch(
        countedAt.seconds.toInt() * Duration.microsecondsPerSecond +
            (countedAt.nanos ~/ 1000),
        isUtc: true,
      ),
    );
  }
}
