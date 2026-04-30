// This is a generated file - do not edit.
//
// Generated from public/community/v1/user.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

import 'user.pb.dart' as $2;
import 'user.pbjson.dart';

export 'user.pb.dart';

abstract class UserServiceBase extends $pb.GeneratedService {
  $async.Future<$2.UpdateMyProfileResponse> updateMyProfile(
      $pb.ServerContext ctx, $2.UpdateMyProfileRequest request);
  $async.Future<$2.GetUserProfileResponse> getUserProfile(
      $pb.ServerContext ctx, $2.GetUserProfileRequest request);
  $async.Future<$2.CreateMyAvatarUploadResponse> createMyAvatarUpload(
      $pb.ServerContext ctx, $2.CreateMyAvatarUploadRequest request);
  $async.Future<$2.FinalizeMyAvatarUploadResponse> finalizeMyAvatarUpload(
      $pb.ServerContext ctx, $2.FinalizeMyAvatarUploadRequest request);

  $pb.GeneratedMessage createRequest($core.String methodName) {
    switch (methodName) {
      case 'UpdateMyProfile':
        return $2.UpdateMyProfileRequest();
      case 'GetUserProfile':
        return $2.GetUserProfileRequest();
      case 'CreateMyAvatarUpload':
        return $2.CreateMyAvatarUploadRequest();
      case 'FinalizeMyAvatarUpload':
        return $2.FinalizeMyAvatarUploadRequest();
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $async.Future<$pb.GeneratedMessage> handleCall($pb.ServerContext ctx,
      $core.String methodName, $pb.GeneratedMessage request) {
    switch (methodName) {
      case 'UpdateMyProfile':
        return updateMyProfile(ctx, request as $2.UpdateMyProfileRequest);
      case 'GetUserProfile':
        return getUserProfile(ctx, request as $2.GetUserProfileRequest);
      case 'CreateMyAvatarUpload':
        return createMyAvatarUpload(
            ctx, request as $2.CreateMyAvatarUploadRequest);
      case 'FinalizeMyAvatarUpload':
        return finalizeMyAvatarUpload(
            ctx, request as $2.FinalizeMyAvatarUploadRequest);
      default:
        throw $core.ArgumentError('Unknown method: $methodName');
    }
  }

  $core.Map<$core.String, $core.dynamic> get $json => UserServiceBase$json;
  $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
      get $messageJson => UserServiceBase$messageJson;
}
