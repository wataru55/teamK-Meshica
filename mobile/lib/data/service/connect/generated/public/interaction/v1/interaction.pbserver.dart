// This is a generated file - do not edit.
//
// Generated from public/interaction/v1/interaction.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

import 'interaction.pb.dart' as $0;
import 'interaction.pbjson.dart';

export 'interaction.pb.dart';

abstract class InteractionServiceBase extends $pb.GeneratedService {
  $async.Future<$0.ListPartiesResponse> listParties(
      $pb.ServerContext ctx, $0.ListPartiesRequest request);
  $async.Future<$0.SendPartyMessageResponse> sendPartyMessage(
      $pb.ServerContext ctx, $0.SendPartyMessageRequest request);
  $async.Future<$0.ListPartyMessagesResponse> listPartyMessages(
      $pb.ServerContext ctx, $0.ListPartyMessagesRequest request);
  $async.Future<$0.ListPartyParticipantsResponse> listPartyParticipants(
      $pb.ServerContext ctx, $0.ListPartyParticipantsRequest request);
  $async.Future<$0.PartyMessageEvent> subscribeMyMessageEvents(
      $pb.ServerContext ctx, $0.SubscribeMyMessageEventsRequest request);

  $pb.GeneratedMessage createRequest($core.String methodName) {
    switch (methodName) {
      case 'ListParties':
        return $0.ListPartiesRequest();
      case 'SendPartyMessage':
        return $0.SendPartyMessageRequest();
      case 'ListPartyMessages':
        return $0.ListPartyMessagesRequest();
      case 'ListPartyParticipants':
        return $0.ListPartyParticipantsRequest();
      case 'SubscribeMyMessageEvents':
        return $0.SubscribeMyMessageEventsRequest();
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $async.Future<$pb.GeneratedMessage> handleCall($pb.ServerContext ctx,
      $core.String methodName, $pb.GeneratedMessage request) {
    switch (methodName) {
      case 'ListParties':
        return listParties(ctx, request as $0.ListPartiesRequest);
      case 'SendPartyMessage':
        return sendPartyMessage(ctx, request as $0.SendPartyMessageRequest);
      case 'ListPartyMessages':
        return listPartyMessages(ctx, request as $0.ListPartyMessagesRequest);
      case 'ListPartyParticipants':
        return listPartyParticipants(
            ctx, request as $0.ListPartyParticipantsRequest);
      case 'SubscribeMyMessageEvents':
        return subscribeMyMessageEvents(
            ctx, request as $0.SubscribeMyMessageEventsRequest);
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $core.Map<$core.String, $core.dynamic> get $json =>
      InteractionServiceBase$json;
  $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
      get $messageJson => InteractionServiceBase$messageJson;
}
