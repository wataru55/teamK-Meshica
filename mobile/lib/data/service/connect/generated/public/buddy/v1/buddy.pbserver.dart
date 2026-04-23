// This is a generated file - do not edit.
//
// Generated from public/buddy/v1/buddy.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

import 'buddy.pb.dart' as $0;
import 'buddy.pbjson.dart';

export 'buddy.pb.dart';

abstract class BuddyServiceBase extends $pb.GeneratedService {
  $async.Future<$0.CreateBuddyResponse> createBuddy(
      $pb.ServerContext ctx, $0.CreateBuddyRequest request);
  $async.Future<$0.DeleteMyBuddyResponse> deleteMyBuddy(
      $pb.ServerContext ctx, $0.DeleteMyBuddyRequest request);
  $async.Future<$0.GetMyBuddyResponse> getMyBuddy(
      $pb.ServerContext ctx, $0.GetMyBuddyRequest request);

  $pb.GeneratedMessage createRequest($core.String methodName) {
    switch (methodName) {
      case 'CreateBuddy':
        return $0.CreateBuddyRequest();
      case 'DeleteMyBuddy':
        return $0.DeleteMyBuddyRequest();
      case 'GetMyBuddy':
        return $0.GetMyBuddyRequest();
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $async.Future<$pb.GeneratedMessage> handleCall($pb.ServerContext ctx,
      $core.String methodName, $pb.GeneratedMessage request) {
    switch (methodName) {
      case 'CreateBuddy':
        return createBuddy(ctx, request as $0.CreateBuddyRequest);
      case 'DeleteMyBuddy':
        return deleteMyBuddy(ctx, request as $0.DeleteMyBuddyRequest);
      case 'GetMyBuddy':
        return getMyBuddy(ctx, request as $0.GetMyBuddyRequest);
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $core.Map<$core.String, $core.dynamic> get $json => BuddyServiceBase$json;
  $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
      get $messageJson => BuddyServiceBase$messageJson;
}
