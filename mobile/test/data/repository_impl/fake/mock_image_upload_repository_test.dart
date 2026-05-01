import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/data/repository_impl/fake/mock_image_upload_repository.dart';
import 'package:meshica_mobile_app/domain/model/image_upload.dart';

void main() {
  group('正常系', () {
    test('モック upload は S3 送信せず成功相当で完了する', () async {
      final repository = MockImageUploadRepository();

      await repository.upload(
        candidate: const ImageUploadCandidate(
          filePath: '/tmp/avatar.png',
          filename: 'avatar.png',
          contentType: 'image/png',
          sizeBytes: 3,
        ),
        presignedPost: ImageUploadPresignedPost(
          presignedPostUrl: Uri.parse('https://example.com/upload'),
          formFields: const {'key': 'users/u1/avatar.png'},
          objectKey: 'users/u1/avatar.png',
          expiresAt: DateTime.utc(2026, 4, 30, 12, 5),
          maxSizeBytes: 1024,
          allowedContentType: 'image/png',
        ),
      );
    });
  });
}
