// This is a generated file - do not edit.
//
// Generated from public/admin/v1/admin.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

import 'admin.pb.dart' as $0;
import 'admin.pbjson.dart';

export 'admin.pb.dart';

abstract class AdminServiceBase extends $pb.GeneratedService {
  $async.Future<$0.UpdateUserActivationResponse> updateUserActivation(
      $pb.ServerContext ctx, $0.UpdateUserActivationRequest request);
  $async.Future<$0.ListUsersResponse> listUsers(
      $pb.ServerContext ctx, $0.ListUsersRequest request);
  $async.Future<$0.SearchUsersResponse> searchUsers(
      $pb.ServerContext ctx, $0.SearchUsersRequest request);

  $pb.GeneratedMessage createRequest($core.String methodName) {
    switch (methodName) {
      case 'UpdateUserActivation':
        return $0.UpdateUserActivationRequest();
      case 'ListUsers':
        return $0.ListUsersRequest();
      case 'SearchUsers':
        return $0.SearchUsersRequest();
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $async.Future<$pb.GeneratedMessage> handleCall($pb.ServerContext ctx,
      $core.String methodName, $pb.GeneratedMessage request) {
    switch (methodName) {
      case 'UpdateUserActivation':
        return updateUserActivation(
            ctx, request as $0.UpdateUserActivationRequest);
      case 'ListUsers':
        return listUsers(ctx, request as $0.ListUsersRequest);
      case 'SearchUsers':
        return searchUsers(ctx, request as $0.SearchUsersRequest);
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $core.Map<$core.String, $core.dynamic> get $json => AdminServiceBase$json;
  $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
      get $messageJson => AdminServiceBase$messageJson;
}
