//
//  Generated code. Do not modify.
//  source: public/user_social/v1/user_social.proto
//

import "package:connectrpc/connect.dart" as connect;
import "user_social.pb.dart" as publicuser_socialv1user_social;
import "../../../google/protobuf/empty.pb.dart" as googleprotobufempty;

abstract final class UserSocialService {
  /// Fully-qualified name of the UserSocialService service.
  static const name = 'public.user_social.v1.UserSocialService';

  static const updateMyProfile = connect.Spec(
    '/$name/UpdateMyProfile',
    connect.StreamType.unary,
    publicuser_socialv1user_social.UpdateMyProfileRequest.new,
    googleprotobufempty.Empty.new,
  );

  static const getUserProfile = connect.Spec(
    '/$name/GetUserProfile',
    connect.StreamType.unary,
    publicuser_socialv1user_social.GetUserProfileRequest.new,
    publicuser_socialv1user_social.GetUserProfileResponse.new,
  );
}
