import 'package:meshica_mobile_app/data/repository_impl/fake/mock_repository_latency.dart';
import 'package:meshica_mobile_app/domain/model/image_upload.dart';
import 'package:meshica_mobile_app/domain/repository_interface/image_upload_repository.dart';

/// モック起動用の S3 直接画像 upload Repository です。
final class MockImageUploadRepository implements ImageUploadRepository {
  @override
  Future<void> upload({
    required ImageUploadCandidate candidate,
    required ImageUploadPresignedPost presignedPost,
    ImageUploadProgressCallback? onProgress,
  }) async {
    await Future<void>.delayed(mockRepositoryLatency);
  }
}
