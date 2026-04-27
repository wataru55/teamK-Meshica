//
//  Generated code. Do not modify.
//  source: public/community/v1/user.proto
//

import "package:connectrpc/connect.dart" as connect;
import "user.pb.dart" as publiccommunityv1user;
import "user.connect.spec.dart" as specs;

extension type UserServiceClient (connect.Transport _transport) {
  Future<publiccommunityv1user.UpdateMyProfileResponse> updateMyProfile(
    publiccommunityv1user.UpdateMyProfileRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.UserService.updateMyProfile,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<publiccommunityv1user.GetUserProfileResponse> getUserProfile(
    publiccommunityv1user.GetUserProfileRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.UserService.getUserProfile,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<publiccommunityv1user.CreateMyAvatarUploadResponse> createMyAvatarUpload(
    publiccommunityv1user.CreateMyAvatarUploadRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.UserService.createMyAvatarUpload,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<publiccommunityv1user.FinalizeMyAvatarUploadResponse> finalizeMyAvatarUpload(
    publiccommunityv1user.FinalizeMyAvatarUploadRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.UserService.finalizeMyAvatarUpload,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }
}
