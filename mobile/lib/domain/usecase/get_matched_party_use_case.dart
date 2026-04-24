import 'package:meshica_mobile_app/domain/model/matched_party.dart';
import 'package:meshica_mobile_app/domain/repository_interface/matchmaking_session_repository.dart';

/// マッチ成立済みパーティの参加者情報を取得する use case です。
final class GetMatchedPartyUseCase {
  const GetMatchedPartyUseCase(this._repository);

  final MatchmakingSessionRepository _repository;

  /// [partyId] に紐づくパーティ情報を返します。
  Future<MatchedParty> execute({required String partyId}) {
    return _repository.getMatchedParty(partyId: partyId);
  }
}
