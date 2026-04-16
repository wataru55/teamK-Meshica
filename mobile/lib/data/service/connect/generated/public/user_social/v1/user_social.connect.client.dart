//
//  Generated code. Do not modify.
//  source: public/user_social/v1/user_social.proto
//

import "package:connectrpc/connect.dart" as connect;
import "../../../google/protobuf/empty.pb.dart" as googleprotobufempty;
import "user_social.pb.dart" as publicuser_socialv1user_social;
import "user_social.connect.spec.dart" as specs;

extension type UserSocialServiceClient (connect.Transport _transport) {
  Future<googleprotobufempty.Empty> updateMyProfile(
    publicuser_socialv1user_social.UpdateMyProfileRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.UserSocialService.updateMyProfile,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }

  Future<publicuser_socialv1user_social.GetUserProfileResponse> getUserProfile(
    publicuser_socialv1user_social.GetUserProfileRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.UserSocialService.getUserProfile,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }
}
