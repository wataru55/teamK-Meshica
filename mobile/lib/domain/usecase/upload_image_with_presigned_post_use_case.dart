import 'package:meshica_mobile_app/domain/model/image_upload.dart';
import 'package:meshica_mobile_app/domain/repository_interface/image_upload_repository.dart';

/// presigned POST 条件で S3 へ画像を直接 upload する汎用 use case です。
final class UploadImageWithPresignedPostUseCase {
  const UploadImageWithPresignedPostUseCase(this._repository);

  final ImageUploadRepository _repository;

  /// [candidate] の画像 binary を [presignedPost] に従って S3 へ送信します。
  Future<void> execute({
    required ImageUploadCandidate candidate,
    required ImageUploadPresignedPost presignedPost,
    ImageUploadProgressCallback? onProgress,
  }) {
    return _repository.upload(
      candidate: candidate,
      presignedPost: presignedPost,
      onProgress: onProgress,
    );
  }
}
