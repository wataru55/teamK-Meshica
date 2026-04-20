import 'package:meshica_mobile_app/data/service/connect/generated/public/community/v1/user.pb.dart';
import 'package:meshica_mobile_app/domain/model/organization_model.dart';
import 'package:meshica_mobile_app/domain/model/profile.dart';

extension ProfileUserMapper on User {
  Profile toProfile({required bool isLoginUser}) {
    return Profile(
      userId: userId,
      name: name,
      organization: OrganizationModel(
        id: organization.id,
        name: organization.orgName,
      ),
      isLoginUser: isLoginUser,
      bio: hasBio() ? bio : null,
      avatarPath: hasAvatarPath() ? avatarPath : null,
    );
  }
}
