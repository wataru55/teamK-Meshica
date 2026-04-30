//
//  Generated code. Do not modify.
//  source: public/community/v1/user.proto
//

import "package:connectrpc/connect.dart" as connect;
import "user.pb.dart" as publiccommunityv1user;

abstract final class UserService {
  /// Fully-qualified name of the UserService service.
  static const name = 'public.community.v1.UserService';

  static const updateMyProfile = connect.Spec(
    '/$name/UpdateMyProfile',
    connect.StreamType.unary,
    publiccommunityv1user.UpdateMyProfileRequest.new,
    publiccommunityv1user.UpdateMyProfileResponse.new,
  );

  static const getUserProfile = connect.Spec(
    '/$name/GetUserProfile',
    connect.StreamType.unary,
    publiccommunityv1user.GetUserProfileRequest.new,
    publiccommunityv1user.GetUserProfileResponse.new,
  );

  static const createMyAvatarUpload = connect.Spec(
    '/$name/CreateMyAvatarUpload',
    connect.StreamType.unary,
    publiccommunityv1user.CreateMyAvatarUploadRequest.new,
    publiccommunityv1user.CreateMyAvatarUploadResponse.new,
  );

  static const finalizeMyAvatarUpload = connect.Spec(
    '/$name/FinalizeMyAvatarUpload',
    connect.StreamType.unary,
    publiccommunityv1user.FinalizeMyAvatarUploadRequest.new,
    publiccommunityv1user.FinalizeMyAvatarUploadResponse.new,
  );
}
