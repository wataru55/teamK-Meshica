import 'package:meshica_mobile_app/data/repository_impl/matchmaking_session_repository_mapper.dart';
import 'package:meshica_mobile_app/data/service/connect/generated/public/interaction/v1/interaction.pb.dart';
import 'package:meshica_mobile_app/data/service/connect/generated/public/matchmaking/v1/matchmaking.pb.dart';
import 'package:meshica_mobile_app/data/service/matchmaking_session_api_service.dart';
import 'package:meshica_mobile_app/data/service/party_participants_api_service.dart';
import 'package:meshica_mobile_app/domain/model/matched_party.dart';
import 'package:meshica_mobile_app/domain/repository_interface/matchmaking_session_repository.dart';

/// マッチメイキング関連 API の応答を domain 契約へ変換する Repository 実装です。
final class MatchmakingSessionRepositoryImpl
    implements MatchmakingSessionRepository {
  const MatchmakingSessionRepositoryImpl(
    this._matchmakingSessionApiService,
    this._partyParticipantsApiService,
  );

  final MatchmakingSessionApiService _matchmakingSessionApiService;
  final PartyParticipantsApiService _partyParticipantsApiService;

  /// マッチメイキング開始ストリームから、成立済みの `partyId` のみを流します。
  @override
  Stream<String> startMatchmaking() async* {
    final responses = _matchmakingSessionApiService.startMatchmaking(
      StartMatchmakingRequest(),
    );

    await for (final response in responses) {
      final partyId = response.toMatchedPartyIdOrNull();
      if (partyId == null) {
        continue;
      }

      yield partyId;
    }
  }

  /// 現在進行中のマッチメイキング待機をキャンセルします。
  @override
  Future<void> cancelMatchmaking() async {
    await _matchmakingSessionApiService.cancelMatchmaking(
      CancelMatchmakingRequest(),
    );
  }

  /// 指定した [partyId] の参加者一覧を取得し、`MatchedParty` へ変換します。
  @override
  Future<MatchedParty> getMatchedParty({required String partyId}) async {
    final response = await _partyParticipantsApiService.listPartyParticipants(
      ListPartyParticipantsRequest(partyId: partyId),
    );

    return response.toMatchedParty(partyId: partyId);
  }
}
