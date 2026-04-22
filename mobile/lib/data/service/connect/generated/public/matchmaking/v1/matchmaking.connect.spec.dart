//
//  Generated code. Do not modify.
//  source: public/matchmaking/v1/matchmaking.proto
//

import "package:connectrpc/connect.dart" as connect;
import "matchmaking.pb.dart" as publicmatchmakingv1matchmaking;

abstract final class MatchmakingService {
  /// Fully-qualified name of the MatchmakingService service.
  static const name = 'public.matchmaking.v1.MatchmakingService';

  static const getMyMatchmakingStatus = connect.Spec(
    '/$name/GetMyMatchmakingStatus',
    connect.StreamType.unary,
    publicmatchmakingv1matchmaking.GetMyMatchmakingStatusRequest.new,
    publicmatchmakingv1matchmaking.GetMyMatchmakingStatusResponse.new,
  );

  static const startMatchmaking = connect.Spec(
    '/$name/StartMatchmaking',
    connect.StreamType.server,
    publicmatchmakingv1matchmaking.StartMatchmakingRequest.new,
    publicmatchmakingv1matchmaking.StartMatchmakingResponse.new,
  );

  static const cancelMatchmaking = connect.Spec(
    '/$name/CancelMatchmaking',
    connect.StreamType.unary,
    publicmatchmakingv1matchmaking.CancelMatchmakingRequest.new,
    publicmatchmakingv1matchmaking.CancelMatchmakingResponse.new,
  );

  static const subscribeWaitingUserCount = connect.Spec(
    '/$name/SubscribeWaitingUserCount',
    connect.StreamType.server,
    publicmatchmakingv1matchmaking.SubscribeWaitingUserCountRequest.new,
    publicmatchmakingv1matchmaking.SubscribeWaitingUserCountResponse.new,
  );
}
