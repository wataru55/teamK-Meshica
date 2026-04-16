//
//  Generated code. Do not modify.
//  source: public/community/v1/user.proto
//

import "package:connectrpc/connect.dart" as connect;
import "user.pb.dart" as publiccommunityv1user;
import "../../../google/protobuf/empty.pb.dart" as googleprotobufempty;

abstract final class UserService {
  /// Fully-qualified name of the UserService service.
  static const name = 'public.community.v1.UserService';

  static const updateMyProfile = connect.Spec(
    '/$name/UpdateMyProfile',
    connect.StreamType.unary,
    publiccommunityv1user.UpdateMyProfileRequest.new,
    googleprotobufempty.Empty.new,
  );

  static const getUserProfile = connect.Spec(
    '/$name/GetUserProfile',
    connect.StreamType.unary,
    publiccommunityv1user.GetUserProfileRequest.new,
    publiccommunityv1user.GetUserProfileResponse.new,
  );
}
