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
  $async.Future<$0.ActivateUserResponse> activateUser(
      $pb.ServerContext ctx, $0.ActivateUserRequest request);
  $async.Future<$0.DeactivateUserResponse> deactivateUser(
      $pb.ServerContext ctx, $0.DeactivateUserRequest request);
  $async.Future<$0.GetAllUsersResponse> getAllUsers(
      $pb.ServerContext ctx, $0.GetAllUsersRequest request);
  $async.Future<$0.SearchUsersResponse> searchUsers(
      $pb.ServerContext ctx, $0.SearchUsersRequest request);

  $pb.GeneratedMessage createRequest($core.String methodName) {
    switch (methodName) {
      case 'ActivateUser':
        return $0.ActivateUserRequest();
      case 'DeactivateUser':
        return $0.DeactivateUserRequest();
      case 'GetAllUsers':
        return $0.GetAllUsersRequest();
      case 'SearchUsers':
        return $0.SearchUsersRequest();
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $async.Future<$pb.GeneratedMessage> handleCall($pb.ServerContext ctx,
      $core.String methodName, $pb.GeneratedMessage request) {
    switch (methodName) {
      case 'ActivateUser':
        return activateUser(ctx, request as $0.ActivateUserRequest);
      case 'DeactivateUser':
        return deactivateUser(ctx, request as $0.DeactivateUserRequest);
      case 'GetAllUsers':
        return getAllUsers(ctx, request as $0.GetAllUsersRequest);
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
