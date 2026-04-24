import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/data/service/connect/generated/public/matchmaking/v1/matchmaking.pbenum.dart'
    as matchmaking_pb;
import 'package:meshica_mobile_app/domain/model/matchmaking_status.dart'
    as domain_model;

extension MatchmakingStatusMapper on matchmaking_pb.MatchmakingStatus {
  domain_model.MatchmakingStatus toDomain() {
    return switch (this) {
      matchmaking_pb.MatchmakingStatus.MATCHMAKING_STATUS_NONE =>
        domain_model.MatchmakingStatus.none,
      matchmaking_pb.MatchmakingStatus.MATCHMAKING_STATUS_WAITING =>
        domain_model.MatchmakingStatus.waiting,
      _ => throw UnknownDomainException(
        message: 'Unexpected matchmaking status: $name',
        cause: this,
      ),
    };
  }
}
