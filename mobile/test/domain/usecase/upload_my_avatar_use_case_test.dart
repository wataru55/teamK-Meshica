import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/domain/model/image_upload.dart';
import 'package:meshica_mobile_app/domain/model/organization_model.dart';
import 'package:meshica_mobile_app/domain/model/profile.dart';
import 'package:meshica_mobile_app/domain/repository_interface/avatar_upload_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/image_upload_repository.dart';
import 'package:meshica_mobile_app/domain/usecase/upload_image_with_presigned_post_use_case.dart';
import 'package:meshica_mobile_app/domain/usecase/upload_my_avatar_use_case.dart';

void main() {
  group('正常系', () {
    test('create API、S3 upload、finalize API の順に実行する', () async {
      final events = <String>[];
      final avatarRepository = _FakeAvatarUploadRepository(events: events);
      final imageRepository = _FakeImageUploadRepository(events: events);
      final useCase = UploadMyAvatarUseCase(
        avatarUploadRepository: avatarRepository,
        uploadImageUseCase: UploadImageWithPresignedPostUseCase(
          imageRepository,
        ),
      );
      final progresses = <ImageUploadProgress>[];

      final profile = await useCase.execute(
        candidate: _candidate(),
        onUploadStarted: () => events.add('upload-started'),
        onProgress: progresses.add,
        onFinalizing: () => events.add('finalizing'),
      );

      expect(profile.avatarUrl, 'https://example.com/avatar.png');
      expect(imageRepository.lastCandidate, _candidate());
      expect(imageRepository.lastPresignedPost, _presignedPost());
      expect(progresses, const [
        ImageUploadProgress(sentBytes: 1, totalBytes: 2),
      ]);
      expect(events, [
        'create',
        'upload-started',
        'upload',
        'finalizing',
        'finalize',
      ]);
    });
  });

  group('異常系', () {
    test('S3 upload が失敗した場合は finalize API を呼ばない', () async {
      final events = <String>[];
      final avatarRepository = _FakeAvatarUploadRepository(events: events);
      final imageRepository = _FakeImageUploadRepository(
        events: events,
        exception: const ImageUploadException(
          reason: ImageUploadFailureReason.s3UploadFailed,
          message: 'upload failed',
        ),
      );
      final useCase = UploadMyAvatarUseCase(
        avatarUploadRepository: avatarRepository,
        uploadImageUseCase: UploadImageWithPresignedPostUseCase(
          imageRepository,
        ),
      );

      await expectLater(
        useCase.execute(candidate: _candidate()),
        throwsA(isA<ImageUploadException>()),
      );

      expect(events, ['create', 'upload']);
      expect(avatarRepository.finalizeCallCount, 0);
    });
  });
}

ImageUploadCandidate _candidate() {
  return const ImageUploadCandidate(
    filePath: '/tmp/avatar.png',
    filename: 'avatar.png',
    contentType: 'image/png',
    sizeBytes: 123,
  );
}

ImageUploadPresignedPost _presignedPost() {
  return ImageUploadPresignedPost(
    presignedPostUrl: Uri.parse('https://example.com/upload'),
    formFields: const {'key': 'users/u1/avatar.png'},
    objectKey: 'users/u1/avatar.png',
    expiresAt: DateTime.utc(2026, 5, 1, 12, 5),
    maxSizeBytes: 1024,
    allowedContentType: 'image/png',
  );
}

const _updatedProfile = Profile(
  userId: 'user-1',
  name: 'Taro',
  organization: OrganizationModel(id: 'org-1', name: 'Meshica'),
  isLoginUser: true,
  bio: 'Hello',
  avatarUrl: 'https://example.com/avatar.png',
);

final class _FakeAvatarUploadRepository implements AvatarUploadRepository {
  _FakeAvatarUploadRepository({required this.events});

  final List<String> events;
  int finalizeCallCount = 0;

  @override
  Future<ImageUploadPresignedPost> createMyAvatarUpload({
    required ImageUploadCandidate candidate,
  }) async {
    events.add('create');
    return _presignedPost();
  }

  @override
  Future<Profile> finalizeMyAvatarUpload({required String objectKey}) async {
    finalizeCallCount += 1;
    events.add('finalize');
    return _updatedProfile;
  }
}

final class _FakeImageUploadRepository implements ImageUploadRepository {
  _FakeImageUploadRepository({required this.events, this.exception});

  final List<String> events;
  final AppException? exception;
  ImageUploadCandidate? lastCandidate;
  ImageUploadPresignedPost? lastPresignedPost;

  @override
  Future<void> upload({
    required ImageUploadCandidate candidate,
    required ImageUploadPresignedPost presignedPost,
    ImageUploadProgressCallback? onProgress,
  }) async {
    events.add('upload');
    lastCandidate = candidate;
    lastPresignedPost = presignedPost;

    final exception = this.exception;
    if (exception != null) {
      throw exception;
    }

    onProgress?.call(const ImageUploadProgress(sentBytes: 1, totalBytes: 2));
  }
}
