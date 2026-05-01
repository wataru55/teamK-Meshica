import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:meshica_mobile_app/domain/model/image_upload.dart';
import 'package:meshica_mobile_app/domain/model/organization_model.dart';
import 'package:meshica_mobile_app/domain/model/picked_local_image_file.dart';
import 'package:meshica_mobile_app/domain/model/profile.dart';
import 'package:meshica_mobile_app/domain/repository_interface/avatar_upload_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/image_upload_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/local_image_picker_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/profile_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/providers.dart';
import 'package:meshica_mobile_app/presentation/pages/profile_edit/state/profile_edit_page_controller.dart';
import 'package:meshica_mobile_app/presentation/pages/profile_edit/state/profile_edit_page_state.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

@GenerateNiceMocks([MockSpec<ProfileRepository>()])
import 'profile_edit_page_controller_test.mocks.dart';

void main() {
  group('ProfileEditPageController', () {
    test('buildで渡されたプロフィールを初期値として使う', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final provider = profileEditPageControllerProvider(
        initialProfile: _initialProfile,
      );

      final state = await container.read(provider.future);

      expect(state.profile, _initialProfile);
      expect(state.isSubmitting, isFalse);
    });

    test('saveで変更された項目だけを送って最新プロフィールを反映する', () async {
      final repository = MockProfileRepository();
      when(
        repository.updateMyProfile(
          const ProfileUpdateInput(name: 'Updated Taro', bio: 'Updated bio'),
        ),
      ).thenAnswer(
        (_) async => const Profile(
          userId: 'user-1',
          name: 'Updated Taro',
          organization: OrganizationModel(id: 'org-1', name: 'Meshica'),
          isLoginUser: true,
          bio: 'Updated bio',
        ),
      );
      final container = ProviderContainer(
        overrides: [profileRepositoryProvider.overrideWithValue(repository)],
      );
      addTearDown(container.dispose);

      final provider = profileEditPageControllerProvider(
        initialProfile: _initialProfile,
      );

      await container.read(provider.future);

      final updatedProfile = await container
          .read(provider.notifier)
          .save(name: 'Updated Taro', bio: 'Updated bio');

      verify(
        repository.updateMyProfile(
          const ProfileUpdateInput(name: 'Updated Taro', bio: 'Updated bio'),
        ),
      ).called(1);
      expect(updatedProfile?.name, 'Updated Taro');
      expect(
        container.read(provider).asData?.value.profile,
        updatedProfile,
      );
    });

    test('save失敗時も入力前のプロフィールを保持しつつエラー表示を出す', () async {
      final repository = MockProfileRepository();
      when(
        repository.updateMyProfile(
          const ProfileUpdateInput(name: 'Updated Taro'),
        ),
      ).thenAnswer((_) async {
        throw const FormatException('save failed');
      });
      final container = ProviderContainer(
        overrides: [profileRepositoryProvider.overrideWithValue(repository)],
      );
      addTearDown(container.dispose);

      final provider = profileEditPageControllerProvider(
        initialProfile: _initialProfile,
      );

      await container.read(provider.future);

      final updatedProfile = await container
          .read(provider.notifier)
          .save(name: 'Updated Taro', bio: 'Hello');

      expect(updatedProfile, isNull);
      verify(
        repository.updateMyProfile(
          const ProfileUpdateInput(name: 'Updated Taro'),
        ),
      ).called(1);
      final currentState = container.read(provider);
      expect(currentState.asData?.value.profile, _initialProfile);
      expect(currentState.asData?.value.isSubmitting, isFalse);
      expect(currentState.asData?.value.submissionErrorMessage, 'save failed');
    });

    test('uploadAvatar成功時に最新avatarと進捗状態を反映する', () async {
      final localImageRepository = _FakeLocalImagePickerRepository();
      final imageUploadRepository = _FakeImageUploadRepository();
      final avatarUploadRepository = _FakeAvatarUploadRepository();
      final container = ProviderContainer(
        overrides: [
          localImagePickerRepositoryProvider.overrideWithValue(
            localImageRepository,
          ),
          imageUploadRepositoryProvider.overrideWithValue(
            imageUploadRepository,
          ),
          avatarUploadRepositoryProvider.overrideWithValue(
            avatarUploadRepository,
          ),
        ],
      );
      addTearDown(container.dispose);

      final provider = profileEditPageControllerProvider(
        initialProfile: _initialProfile,
      );

      await container.read(provider.future);

      final updatedProfile = await container
          .read(provider.notifier)
          .uploadAvatar(source: LocalImagePickSource.gallery);

      expect(localImageRepository.lastSource, LocalImagePickSource.gallery);
      expect(imageUploadRepository.lastCandidate, _candidate);
      expect(imageUploadRepository.lastPresignedPost, _presignedPost);
      expect(avatarUploadRepository.finalizeCallCount, 1);
      expect(updatedProfile?.avatarUrl, 'https://example.com/avatar.png');
      final currentState = container.read(provider).asData?.value;
      expect(currentState?.profile.avatarUrl, 'https://example.com/avatar.png');
      expect(
        currentState?.avatarUploadStatus,
        ProfileAvatarUploadStatus.success,
      );
      expect(currentState?.avatarUploadProgress, isNull);
    });

    test('uploadAvatar編集中にcrop状態を反映する', () async {
      final editCompleter = Completer<PickedLocalImageFile?>();
      final localImageRepository = _FakeLocalImagePickerRepository(
        editCompleter: editCompleter,
        phases: const [LocalImageEditPhase.cropping],
      );
      final container = ProviderContainer(
        overrides: [
          localImagePickerRepositoryProvider.overrideWithValue(
            localImageRepository,
          ),
          imageUploadRepositoryProvider.overrideWithValue(
            _FakeImageUploadRepository(),
          ),
          avatarUploadRepositoryProvider.overrideWithValue(
            _FakeAvatarUploadRepository(),
          ),
        ],
      );
      addTearDown(container.dispose);

      final provider = profileEditPageControllerProvider(
        initialProfile: _initialProfile,
      );
      final subscription = container.listen(provider, (_, _) {});
      addTearDown(subscription.close);

      await container.read(provider.future);

      final uploadFuture = container
          .read(provider.notifier)
          .uploadAvatar(source: LocalImagePickSource.gallery);
      await Future<void>.delayed(Duration.zero);

      expect(
        container.read(provider).asData?.value.avatarUploadStatus,
        ProfileAvatarUploadStatus.cropping,
      );

      editCompleter.complete(null);
      await uploadFuture;
    });
  });
}

const _initialProfile = Profile(
  userId: 'user-1',
  name: 'Taro',
  organization: OrganizationModel(id: 'org-1', name: 'Meshica'),
  isLoginUser: true,
  bio: 'Hello',
);

const _pickedImage = PickedLocalImageFile(
  filePath: '/tmp/picked.png',
  filename: 'picked.png',
  contentType: 'image/png',
  sizeBytes: 456,
);

const _editedImage = PickedLocalImageFile(
  filePath: '/tmp/avatar.png',
  filename: 'avatar.png',
  contentType: 'image/png',
  sizeBytes: 123,
);

const _candidate = ImageUploadCandidate(
  filePath: '/tmp/avatar.png',
  filename: 'avatar.png',
  contentType: 'image/png',
  sizeBytes: 123,
);

final _presignedPost = ImageUploadPresignedPost(
  presignedPostUrl: Uri.parse('https://example.com/upload'),
  formFields: const {'key': 'users/u1/avatar.png'},
  objectKey: 'users/u1/avatar.png',
  expiresAt: DateTime.utc(2026, 5, 1, 12, 5),
  maxSizeBytes: 1024,
  allowedContentType: 'image/png',
);

const _updatedAvatarProfile = Profile(
  userId: 'user-1',
  name: 'Taro',
  organization: OrganizationModel(id: 'org-1', name: 'Meshica'),
  isLoginUser: true,
  bio: 'Hello',
  avatarUrl: 'https://example.com/avatar.png',
);

final class _FakeLocalImagePickerRepository
    implements LocalImagePickerRepository {
  _FakeLocalImagePickerRepository({
    this.editCompleter,
    this.phases = const [
      LocalImageEditPhase.cropping,
      LocalImageEditPhase.processing,
    ],
  });

  final Completer<PickedLocalImageFile?>? editCompleter;
  final List<LocalImageEditPhase> phases;
  LocalImagePickSource? lastSource;

  @override
  Future<PickedLocalImageFile?> pickImage({
    required LocalImagePickSource source,
  }) async {
    lastSource = source;
    return _pickedImage;
  }

  @override
  Future<PickedLocalImageFile?> editImage({
    required PickedLocalImageFile image,
    required LocalImageEditOptions options,
    LocalImageEditPhaseChanged? onPhaseChanged,
  }) async {
    expect(image, _pickedImage);
    if (onPhaseChanged != null) {
      phases.forEach(onPhaseChanged);
    }
    final completer = editCompleter;
    if (completer != null) {
      return completer.future;
    }

    return _editedImage;
  }
}

final class _FakeImageUploadRepository implements ImageUploadRepository {
  ImageUploadCandidate? lastCandidate;
  ImageUploadPresignedPost? lastPresignedPost;

  @override
  Future<void> upload({
    required ImageUploadCandidate candidate,
    required ImageUploadPresignedPost presignedPost,
    ImageUploadProgressCallback? onProgress,
  }) async {
    lastCandidate = candidate;
    lastPresignedPost = presignedPost;
    onProgress?.call(const ImageUploadProgress(sentBytes: 1, totalBytes: 2));
  }
}

final class _FakeAvatarUploadRepository implements AvatarUploadRepository {
  int finalizeCallCount = 0;

  @override
  Future<ImageUploadPresignedPost> createMyAvatarUpload({
    required ImageUploadCandidate candidate,
  }) async {
    expect(candidate, _candidate);
    return _presignedPost;
  }

  @override
  Future<Profile> finalizeMyAvatarUpload({required String objectKey}) async {
    expect(objectKey, _presignedPost.objectKey);
    finalizeCallCount += 1;
    return _updatedAvatarProfile;
  }
}
