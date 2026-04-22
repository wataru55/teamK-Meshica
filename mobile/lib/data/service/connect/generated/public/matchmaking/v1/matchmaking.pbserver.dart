// This is a generated file - do not edit.
//
// Generated from public/matchmaking/v1/matchmaking.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

import 'matchmaking.pb.dart' as $0;
import 'matchmaking.pbjson.dart';

export 'matchmaking.pb.dart';

abstract class MatchmakingServiceBase extends $pb.GeneratedService {
  $async.Future<$0.GetMyMatchmakingStatusResponse> getMyMatchmakingStatus(
      $pb.ServerContext ctx, $0.GetMyMatchmakingStatusRequest request);
  $async.Future<$0.StartMatchmakingResponse> startMatchmaking(
      $pb.ServerContext ctx, $0.StartMatchmakingRequest request);
  $async.Future<$0.CancelMatchmakingResponse> cancelMatchmaking(
      $pb.ServerContext ctx, $0.CancelMatchmakingRequest request);
  $async.Future<$0.SubscribeWaitingUserCountResponse> subscribeWaitingUserCount(
      $pb.ServerContext ctx, $0.SubscribeWaitingUserCountRequest request);

  $pb.GeneratedMessage createRequest($core.String methodName) {
    switch (methodName) {
      case 'GetMyMatchmakingStatus':
        return $0.GetMyMatchmakingStatusRequest();
      case 'StartMatchmaking':
        return $0.StartMatchmakingRequest();
      case 'CancelMatchmaking':
        return $0.CancelMatchmakingRequest();
      case 'SubscribeWaitingUserCount':
        return $0.SubscribeWaitingUserCountRequest();
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $async.Future<$pb.GeneratedMessage> handleCall($pb.ServerContext ctx,
      $core.String methodName, $pb.GeneratedMessage request) {
    switch (methodName) {
      case 'GetMyMatchmakingStatus':
        return getMyMatchmakingStatus(
            ctx, request as $0.GetMyMatchmakingStatusRequest);
      case 'StartMatchmaking':
        return startMatchmaking(ctx, request as $0.StartMatchmakingRequest);
      case 'CancelMatchmaking':
        return cancelMatchmaking(ctx, request as $0.CancelMatchmakingRequest);
      case 'SubscribeWaitingUserCount':
        return subscribeWaitingUserCount(
            ctx, request as $0.SubscribeWaitingUserCountRequest);
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $core.Map<$core.String, $core.dynamic> get $json =>
      MatchmakingServiceBase$json;
  $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
      get $messageJson => MatchmakingServiceBase$messageJson;
}
