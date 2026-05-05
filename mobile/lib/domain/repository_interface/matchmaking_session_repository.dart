import 'package:meshica_mobile_app/domain/model/device_location.dart';
import 'package:meshica_mobile_app/domain/model/matched_party.dart';

/// マッチメイキング画面の page-flow を扱う domain 契約です。
abstract interface class MatchmakingSessionRepository {
  /// マッチメイキングを開始し、成立時の `partyId` を stream で返します。
  ///
  /// [location] は開始直前に取得した端末現在地です。
  ///
  /// stream の購読停止や再購読の制御は呼び出し側が担います。
  Stream<String> startMatchmaking(DeviceLocation location);

  /// 現在のマッチメイキング待機をキャンセルします。
  Future<void> cancelMatchmaking();

  /// 指定した [partyId] に紐づく参加者情報を取得します。
  Future<MatchedParty> getMatchedParty({required String partyId});
}
