import 'package:meshica_mobile_app/data/repository_impl/profile_repository_mapper.dart';
import 'package:meshica_mobile_app/data/service/connect/generated/public/community/v1/user.pb.dart';
import 'package:meshica_mobile_app/data/service/profile_api_service.dart';
import 'package:meshica_mobile_app/domain/model/profile.dart';
import 'package:meshica_mobile_app/domain/repository_interface/profile_repository.dart';

final class ProfileRepositoryImpl implements ProfileRepository {
  const ProfileRepositoryImpl(this._apiService);

  final ProfileApiService _apiService;

  @override
  Future<Profile> getUserProfile({required String userId}) async {
    final response = await _apiService.getUserProfile(
      GetUserProfileRequest(userId: userId),
    );

    return response.user.toProfile(isLoginUser: response.isLoginUser);
  }

  @override
  Future<Profile> updateMyProfile(ProfileUpdateInput input) async {
    final response = await _apiService.updateMyProfile(
      _buildUpdateMyProfileRequest(input),
    );

    return response.user.toProfile(isLoginUser: true);
  }

  UpdateMyProfileRequest _buildUpdateMyProfileRequest(
    ProfileUpdateInput input,
  ) {
    final request = UpdateMyProfileRequest();

    if (input.name != null) {
      request.name = input.name!;
    }
    if (input.bio != null) {
      request.bio = input.bio!;
    }

    return request;
  }
}
