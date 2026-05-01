import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/data/repository_impl/image_upload_repository_impl.dart';
import 'package:meshica_mobile_app/data/service/image_upload_service.dart';
import 'package:meshica_mobile_app/domain/model/image_upload.dart';

void main() {
  group('正常系', () {
    test('ImageUploadService に引数と progress callback をそのまま渡す', () async {
      final service = _FakeImageUploadService();
      final repository = ImageUploadRepositoryImpl(service);
      final candidate = _candidate();
      final presignedPost = _presignedPost();
      final progresses = <ImageUploadProgress>[];

      await repository.upload(
        candidate: candidate,
        presignedPost: presignedPost,
        onProgress: progresses.add,
      );

      expect(service.lastCandidate, candidate);
      expect(service.lastPresignedPost, presignedPost);
      expect(progresses, const [
        ImageUploadProgress(sentBytes: 1, totalBytes: 2),
      ]);
    });
  });

  group('異常系', () {
    test('upload service の AppException を別分類へ変換せず伝播する', () async {
      final exceptions = <AppException>[
        const ImageUploadException(
          reason: ImageUploadFailureReason.s3UploadFailed,
          message: 'upload failed',
        ),
        const NetworkException(message: 'network failed'),
        const RequestCanceledException(message: 'canceled'),
      ];

      for (final exception in exceptions) {
        final repository = ImageUploadRepositoryImpl(
          _FakeImageUploadService(exception: exception),
        );

        await expectLater(
          repository.upload(
            candidate: _candidate(),
            presignedPost: _presignedPost(),
          ),
          throwsA(same(exception)),
        );
      }
    });

    test('未知例外を UnknownDomainException に変換する', () async {
      final cause = Exception('unexpected');
      final repository = ImageUploadRepositoryImpl(
        _FakeImageUploadService(exception: cause),
      );

      final exception = await _captureUnknownDomainException(
        repository.upload(
          candidate: _candidate(),
          presignedPost: _presignedPost(),
        ),
      );

      expect(exception.cause, same(cause));
      expect(exception.stackTrace, isNotNull);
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

Future<UnknownDomainException> _captureUnknownDomainException(
  Future<void> future,
) async {
  try {
    await future;
  } on UnknownDomainException catch (e) {
    return e;
  }

  fail('UnknownDomainException was not thrown');
}

final class _FakeImageUploadService implements ImageUploadService {
  _FakeImageUploadService({this.exception});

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

    onProgress?.call(const ImageUploadProgress(sentBytes: 1, totalBytes: 2));
  }
}
