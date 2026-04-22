//
//  Generated code. Do not modify.
//  source: public/matchmaking/v1/matchmaking.proto
//

import "package:connectrpc/connect.dart" as connect;
import "matchmaking.pb.dart" as publicmatchmakingv1matchmaking;
import "matchmaking.connect.spec.dart" as specs;

extension type MatchmakingServiceClient (connect.Transport _transport) {
  Future<publicmatchmakingv1matchmaking.GetMyMatchmakingStatusResponse> getMyMatchmakingStatus(
    publicmatchmakingv1matchmaking.GetMyMatchmakingStatusRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.MatchmakingService.getMyMatchmakingStatus,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Stream<publicmatchmakingv1matchmaking.StartMatchmakingResponse> startMatchmaking(
    publicmatchmakingv1matchmaking.StartMatchmakingRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).server(
      specs.MatchmakingService.startMatchmaking,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<publicmatchmakingv1matchmaking.CancelMatchmakingResponse> cancelMatchmaking(
    publicmatchmakingv1matchmaking.CancelMatchmakingRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.MatchmakingService.cancelMatchmaking,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Stream<publicmatchmakingv1matchmaking.SubscribeWaitingUserCountResponse> subscribeWaitingUserCount(
    publicmatchmakingv1matchmaking.SubscribeWaitingUserCountRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).server(
      specs.MatchmakingService.subscribeWaitingUserCount,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }
}
