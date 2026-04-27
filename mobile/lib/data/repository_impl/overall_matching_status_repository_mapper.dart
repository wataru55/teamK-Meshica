import 'package:meshica_mobile_app/data/service/connect/generated/public/matchmaking/v1/matchmaking.pb.dart'
    as matchmaking_pb;
import 'package:meshica_mobile_app/data/shared/validator/api_contract_field_validator.dart';
import 'package:meshica_mobile_app/domain/model/overall_matching_status.dart';

/// proto の待機人数レスポンスを domain model へ変換します。
extension SubscribeWaitingUserCountResponseMapper
    on matchmaking_pb.SubscribeWaitingUserCountResponse {
  OverallMatchingStatus toOverallMatchingStatus() {
    validateApiContractField(
      hasWaitingUserCount(),
      message: 'SubscribeWaitingUserCountResponse.waitingUserCount must be set',
      cause: this,
    );

    validateApiContractField(
      hasCountedAt(),
      message: 'SubscribeWaitingUserCountResponse.countedAt must be set',
      cause: this,
    );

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
