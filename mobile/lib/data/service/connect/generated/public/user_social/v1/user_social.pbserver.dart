// This is a generated file - do not edit.
//
// Generated from public/user_social/v1/user_social.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;
import 'package:protobuf/well_known_types/google/protobuf/empty.pb.dart' as $0;

import 'user_social.pb.dart' as $1;
import 'user_social.pbjson.dart';

export 'user_social.pb.dart';

abstract class UserSocialServiceBase extends $pb.GeneratedService {
  $async.Future<$0.Empty> updateMyProfile(
      $pb.ServerContext ctx, $1.UpdateMyProfileRequest request);
  $async.Future<$1.GetUserProfileResponse> getUserProfile(
      $pb.ServerContext ctx, $1.GetUserProfileRequest request);

  $pb.GeneratedMessage createRequest($core.String methodName) {
    switch (methodName) {
      case 'UpdateMyProfile':
        return $1.UpdateMyProfileRequest();
      case 'GetUserProfile':
        return $1.GetUserProfileRequest();
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $async.Future<$pb.GeneratedMessage> handleCall($pb.ServerContext ctx,
      $core.String methodName, $pb.GeneratedMessage request) {
    switch (methodName) {
      case 'UpdateMyProfile':
        return updateMyProfile(ctx, request as $1.UpdateMyProfileRequest);
      case 'GetUserProfile':
        return getUserProfile(ctx, request as $1.GetUserProfileRequest);
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $core.Map<$core.String, $core.dynamic> get $json =>
      UserSocialServiceBase$json;
  $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
      get $messageJson => UserSocialServiceBase$messageJson;
}
