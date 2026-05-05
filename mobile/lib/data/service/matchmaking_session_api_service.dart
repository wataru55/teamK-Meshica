import 'package:connectrpc/connect.dart' as connect;
import 'package:meshica_mobile_app/data/service/connect/generated/public/matchmaking/v1/matchmaking.pb.dart';

/// マッチメイキング待機セッションの入出力を扱う service 契約です。
abstract interface class MatchmakingSessionApiService {
  /// マッチメイキングを開始し、成立時のイベントを stream で受け取ります。
  Stream<StartMatchmakingResponse> startMatchmaking(
    StartMatchmakingV2Request request, {
    connect.AbortSignal? signal,
  });

  /// 現在のマッチメイキング待機をキャンセルします。
  Future<CancelMatchmakingResponse> cancelMatchmaking(
    CancelMatchmakingRequest request,
  );
}
