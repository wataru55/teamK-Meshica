import 'package:meshica_mobile_app/data/service/connect/generated/public/interaction/v1/interaction.pb.dart';

/// パーティ参加者取得 API の入出力を扱う shared service 契約です。
abstract interface class PartyParticipantsApiService {
  /// 指定したパーティの参加者一覧を取得します。
  Future<ListPartyParticipantsResponse> listPartyParticipants(
    ListPartyParticipantsRequest request,
  );
}
