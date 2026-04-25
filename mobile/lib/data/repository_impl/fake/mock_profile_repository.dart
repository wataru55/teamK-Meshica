import 'package:meshica_mobile_app/core/config/mock_app_data.dart';
import 'package:meshica_mobile_app/data/repository_impl/fake/mock_repository_latency.dart';
import 'package:meshica_mobile_app/domain/model/organization_model.dart';
import 'package:meshica_mobile_app/domain/model/profile.dart';
import 'package:meshica_mobile_app/domain/repository_interface/profile_repository.dart';

final class MockProfileRepository implements ProfileRepository {
  MockProfileRepository()
    : _profiles = <String, Profile>{
        MockAppData.currentUserId: const Profile(
          userId: MockAppData.currentUserId,
          name: 'Mock Taro',
          organization: OrganizationModel(id: 'mock-org-1', name: 'Meshica'),
          isLoginUser: true,
          bio: '社内ランチで気軽に話せる人を増やしたいです。',
          avatarUrl: MockAppData.currentUserAvatarUrl,
        ),
        MockAppData.otherUserId: const Profile(
          userId: MockAppData.otherUserId,
          name: 'Mock Hanako',
          organization: OrganizationModel(
            id: 'mock-org-2',
            name: 'Creative Center',
          ),
          isLoginUser: false,
          bio: 'デザインとプロダクトの話が好きです。',
          avatarUrl: MockAppData.otherUserAvatarUrl,
        ),
      };

  final Map<String, Profile> _profiles;

  @override
  Future<Profile> getUserProfile({required String userId}) async {
    await Future<void>.delayed(mockRepositoryLatency);

    final resolvedUserId = userId.trim();
    if (resolvedUserId.isEmpty) {
      throw StateError('userId must not be empty');
    }

    return _profiles.putIfAbsent(
      resolvedUserId,
      () => _buildProfile(userId: resolvedUserId),
    );
  }

  @override
  Future<Profile> updateMyProfile(ProfileUpdateInput input) async {
    await Future<void>.delayed(mockRepositoryLatency);

    final currentProfile = _profiles[MockAppData.currentUserId]!;
    final updatedProfile = currentProfile.copyWith(
      name: input.name ?? currentProfile.name,
      bio: input.bio ?? currentProfile.bio,
      isLoginUser: true,
    );

    _profiles[MockAppData.currentUserId] = updatedProfile;
    return updatedProfile;
  }

  Profile _buildProfile({required String userId}) {
    final suffix = userId.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '').toUpperCase();

    return Profile(
      userId: userId,
      name: 'Mock User ${suffix.isEmpty ? 'GUEST' : suffix}',
      organization: const OrganizationModel(
        id: 'mock-org-3',
        name: 'Lunch Community',
      ),
      isLoginUser: userId == MockAppData.currentUserId,
      bio: 'モックプロフィールです。実 API の代わりにローカルで成功応答を返します。',
    );
  }
}
