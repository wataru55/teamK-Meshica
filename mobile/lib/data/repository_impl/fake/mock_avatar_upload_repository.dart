import 'package:meshica_mobile_app/core/config/mock_app_data.dart';
import 'package:meshica_mobile_app/data/repository_impl/fake/mock_repository_latency.dart';
import 'package:meshica_mobile_app/domain/model/image_upload.dart';
import 'package:meshica_mobile_app/domain/model/organization_model.dart';
import 'package:meshica_mobile_app/domain/model/profile.dart';
import 'package:meshica_mobile_app/domain/repository_interface/avatar_upload_repository.dart';

/// モック起動用の avatar upload Repository です。
final class MockAvatarUploadRepository implements AvatarUploadRepository {
  const MockAvatarUploadRepository();

  @override
  Future<ImageUploadPresignedPost> createMyAvatarUpload({
    required ImageUploadCandidate candidate,
  }) async {
    await Future<void>.delayed(mockRepositoryLatency);

    return ImageUploadPresignedPost(
      presignedPostUrl: Uri.parse('https://example.com/mock-avatar-upload'),
      formFields: const {'key': 'mock/users/current/avatar.png'},
      objectKey: 'mock/users/current/avatar.png',
      expiresAt: DateTime.now().add(const Duration(minutes: 5)),
      maxSizeBytes: 5 * 1024 * 1024,
      allowedContentType: candidate.contentType,
    );
  }

  @override
  Future<Profile> finalizeMyAvatarUpload({required String objectKey}) async {
    await Future<void>.delayed(mockRepositoryLatency);

    return const Profile(
      userId: MockAppData.currentUserId,
      name: 'Mock Taro',
      organization: OrganizationModel(id: 'mock-org-1', name: 'Meshica'),
      isLoginUser: true,
      bio: '社内ランチで気軽に話せる人を増やしたいです。',
      avatarUrl: MockAppData.currentUserAvatarUrl,
    );
  }
}
