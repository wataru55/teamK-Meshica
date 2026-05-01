import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/domain/model/image_upload.dart';
import 'package:meshica_mobile_app/domain/repository_interface/image_upload_repository.dart';
import 'package:meshica_mobile_app/domain/usecase/upload_image_with_presigned_post_use_case.dart';

void main() {
  group('正常系', () {
    test('Repository に引数と progress callback をそのまま渡す', () async {
      final repository = _FakeImageUploadRepository();
      final useCase = UploadImageWithPresignedPostUseCase(repository);
      final candidate = _candidate();
      final presignedPost = _presignedPost();
      final progresses = <ImageUploadProgress>[];

      await useCase.execute(
        candidate: candidate,
        presignedPost: presignedPost,
        onProgress: progresses.add,
      );

      expect(repository.lastCandidate, candidate);
      expect(repository.lastPresignedPost, presignedPost);
      expect(progresses, const [
        ImageUploadProgress(sentBytes: 3, totalBytes: 4),
      ]);
    });
  });

  group('異常系', () {
    test('Repository の例外を握り潰さない', () async {
      const exception = ImageUploadException(
        reason: ImageUploadFailureReason.s3UploadFailed,
        message: 'upload failed',
      );
      final repository = _FakeImageUploadRepository(exception: exception);
      final useCase = UploadImageWithPresignedPostUseCase(repository);

      await expectLater(
        useCase.execute(
          candidate: _candidate(),
          presignedPost: _presignedPost(),
        ),
        throwsA(same(exception)),
      );
    });
  });
}

ImageUploadCandidate _candidate() {
  return const ImageUploadCandidate(
    filePath: '/tmp/avatar.png',
    filename: 'avatar.png',
    contentType: 'image/png',
    sizeBytes: 3,
  );
}

ImageUploadPresignedPost _presignedPost() {
  return ImageUploadPresignedPost(
    presignedPostUrl: Uri.parse('https://example.com/upload'),
    formFields: const {'key': 'users/u1/avatar.png'},
    objectKey: 'users/u1/avatar.png',
    expiresAt: DateTime.utc(2026, 4, 30, 12, 5),
    maxSizeBytes: 1024,
    allowedContentType: 'image/png',
  );
}

final class _FakeImageUploadRepository implements ImageUploadRepository {
  _FakeImageUploadRepository({this.exception});

  final Exception? exception;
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

    final exception = this.exception;
    if (exception != null) {
      throw exception;
    }

    onProgress?.call(const ImageUploadProgress(sentBytes: 3, totalBytes: 4));
  }
}
