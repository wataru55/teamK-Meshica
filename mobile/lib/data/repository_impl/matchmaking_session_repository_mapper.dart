import 'package:meshica_mobile_app/data/service/connect/generated/public/interaction/v1/interaction.pb.dart';
import 'package:meshica_mobile_app/data/service/connect/generated/public/matchmaking/v1/matchmaking.pb.dart';
import 'package:meshica_mobile_app/domain/model/matched_party.dart';

/// `StartMatchmakingResponse` から、マッチ済みの party ID を安全に取り出す拡張です。
extension MatchmakingSessionStartResponseMapper on StartMatchmakingResponse {
  String? toMatchedPartyIdOrNull() {
    if (!hasPartyId()) {
      return null;
    }
    if (partyId.isEmpty) {
      throw StateError(
        'StartMatchmakingResponse.partyId must not be empty when set',
      );
    }

    return partyId;
  }
}

/// `ListPartyParticipantsResponse` を `MatchedParty` に変換する拡張です。
extension PartyParticipantsResponseMapper on ListPartyParticipantsResponse {
  MatchedParty toMatchedParty({required String partyId}) {
    if (users.isEmpty) {
      throw StateError('ListPartyParticipantsResponse.users must not be empty');
    }

    return MatchedParty(
      partyId: partyId,
      participants: users
          .map((participant) => participant.toMatchedPartyParticipant())
          .toList(growable: false),
    );
  }
}

/// 参加者一覧レスポンス内の `User` を `MatchedPartyParticipant` に変換する拡張です。
extension PartyParticipantUserMapper on User {
  MatchedPartyParticipant toMatchedPartyParticipant() {
    if (!hasId() || id.isEmpty) {
      throw StateError('ListPartyParticipantsResponse.users.id is required');
    }
    if (!hasName() || name.isEmpty) {
      throw StateError('ListPartyParticipantsResponse.users.name is required');
    }

    return MatchedPartyParticipant(
      userId: id,
      name: name,
      avatarImageUrl: hasAvatarUrl() ? avatarUrl : null,
    );
  }
}
