// This is a generated file - do not edit.
//
// Generated from public/matchmaking/v1/matchmaking.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

import 'matchmaking.pb.dart' as $1;
import 'matchmaking.pbjson.dart';

export 'matchmaking.pb.dart';

abstract class MatchmakingServiceBase extends $pb.GeneratedService {
  $async.Future<$1.GetMyMatchmakingStatusResponse> getMyMatchmakingStatus(
      $pb.ServerContext ctx, $1.GetMyMatchmakingStatusRequest request);
  $async.Future<$1.StartMatchmakingResponse> startMatchmaking(
      $pb.ServerContext ctx, $1.StartMatchmakingRequest request);
  $async.Future<$1.StartMatchmakingResponse> startMatchmakingV2(
      $pb.ServerContext ctx, $1.StartMatchmakingRequest request);
  $async.Future<$1.CancelMatchmakingResponse> cancelMatchmaking(
      $pb.ServerContext ctx, $1.CancelMatchmakingRequest request);
  $async.Future<$1.SubscribeMyMatchmakingStatusResponse>
      subscribeMyMatchmakingStatus($pb.ServerContext ctx,
          $1.SubscribeMyMatchmakingStatusRequest request);
  $async.Future<$1.SubscribeWaitingUserCountResponse> subscribeWaitingUserCount(
      $pb.ServerContext ctx, $1.SubscribeWaitingUserCountRequest request);
  $async.Future<$1.GetMyBuddyInviteCodeResponse> getMyBuddyInviteCode(
      $pb.ServerContext ctx, $1.GetMyBuddyInviteCodeRequest request);
  $async.Future<$1.CreateBuddyByInviteCodeResponse> createBuddyByInviteCode(
      $pb.ServerContext ctx, $1.CreateBuddyByInviteCodeRequest request);
  $async.Future<$1.DeleteMyBuddyResponse> deleteMyBuddy(
      $pb.ServerContext ctx, $1.DeleteMyBuddyRequest request);

  $pb.GeneratedMessage createRequest($core.String methodName) {
    switch (methodName) {
      case 'GetMyMatchmakingStatus':
        return $1.GetMyMatchmakingStatusRequest();
      case 'StartMatchmaking':
        return $1.StartMatchmakingRequest();
      case 'StartMatchmakingV2':
        return $1.StartMatchmakingRequest();
      case 'CancelMatchmaking':
        return $1.CancelMatchmakingRequest();
      case 'SubscribeMyMatchmakingStatus':
        return $1.SubscribeMyMatchmakingStatusRequest();
      case 'SubscribeWaitingUserCount':
        return $1.SubscribeWaitingUserCountRequest();
      case 'GetMyBuddyInviteCode':
        return $1.GetMyBuddyInviteCodeRequest();
      case 'CreateBuddyByInviteCode':
        return $1.CreateBuddyByInviteCodeRequest();
      case 'DeleteMyBuddy':
        return $1.DeleteMyBuddyRequest();
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $async.Future<$pb.GeneratedMessage> handleCall($pb.ServerContext ctx,
      $core.String methodName, $pb.GeneratedMessage request) {
    switch (methodName) {
      case 'GetMyMatchmakingStatus':
        return getMyMatchmakingStatus(
            ctx, request as $1.GetMyMatchmakingStatusRequest);
      case 'StartMatchmaking':
        return startMatchmaking(ctx, request as $1.StartMatchmakingRequest);
      case 'StartMatchmakingV2':
        return startMatchmakingV2(ctx, request as $1.StartMatchmakingRequest);
      case 'CancelMatchmaking':
        return cancelMatchmaking(ctx, request as $1.CancelMatchmakingRequest);
      case 'SubscribeMyMatchmakingStatus':
        return subscribeMyMatchmakingStatus(
            ctx, request as $1.SubscribeMyMatchmakingStatusRequest);
      case 'SubscribeWaitingUserCount':
        return subscribeWaitingUserCount(
            ctx, request as $1.SubscribeWaitingUserCountRequest);
      case 'GetMyBuddyInviteCode':
        return getMyBuddyInviteCode(
            ctx, request as $1.GetMyBuddyInviteCodeRequest);
      case 'CreateBuddyByInviteCode':
        return createBuddyByInviteCode(
            ctx, request as $1.CreateBuddyByInviteCodeRequest);
      case 'DeleteMyBuddy':
        return deleteMyBuddy(ctx, request as $1.DeleteMyBuddyRequest);
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $core.Map<$core.String, $core.dynamic> get $json =>
      MatchmakingServiceBase$json;
  $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
      get $messageJson => MatchmakingServiceBase$messageJson;
}
