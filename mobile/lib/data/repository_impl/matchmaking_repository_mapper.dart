import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/data/service/connect/generated/public/matchmaking/v1/matchmaking.pb.dart'
    as matchmaking_pb;
import 'package:meshica_mobile_app/data/shared/validator/api_contract_field_validator.dart';
import 'package:meshica_mobile_app/domain/model/buddy_info.dart';
import 'package:meshica_mobile_app/domain/model/matchmaking_status.dart'
    as domain_model;
import 'package:meshica_mobile_app/domain/model/my_buddy.dart';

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

extension BuddyMapper on matchmaking_pb.Buddy {
  BuddyInfo toDomain() {
    validateApiContractNonEmptyString(
      buddyId,
      fieldPath: 'Buddy.buddyId',
      cause: this,
    );
    validateApiContractNonEmptyString(
      buddyUserId,
      fieldPath: 'Buddy.buddyUserId',
      cause: this,
    );

    return BuddyInfo(buddyId: buddyId, buddyUserId: buddyUserId);
  }
}

extension BuddyStatusMapper
    on matchmaking_pb.SubscribeMyMatchmakingStatusResponse {
  MyBuddy toMyBuddy() {
    return switch (buddyStatus) {
      matchmaking_pb.BuddyStatus.BUDDY_STATUS_NONE => const MyBuddy.none(),
      matchmaking_pb.BuddyStatus.BUDDY_STATUS_FAILED => const MyBuddy.failed(),
      matchmaking_pb.BuddyStatus.BUDDY_STATUS_SUCCESS => _successBuddy(),
      _ => throw ValidationException(
        message: 'Unexpected buddy status: ${buddyStatus.name}',
        cause: this,
      ),
    };
  }

  MyBuddy _successBuddy() {
    validateApiContractFieldPresence(
      hasBuddy(),
      fieldPath: 'SubscribeMyMatchmakingStatusResponse.buddy',
      cause: this,
    );

    return MyBuddy.success(buddy: buddy.toDomain());
  }
}
