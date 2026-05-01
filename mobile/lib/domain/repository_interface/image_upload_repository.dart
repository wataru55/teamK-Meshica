import 'package:meshica_mobile_app/domain/model/image_upload.dart';

/// presigned POST 条件で S3 へ画像を直接 upload する Repository 契約です。
abstract interface class ImageUploadRepository {
  /// [candidate] の画像 binary を [presignedPost] に従って S3 へ送信します。
  Future<void> upload({
    required ImageUploadCandidate candidate,
    required ImageUploadPresignedPost presignedPost,
    ImageUploadProgressCallback? onProgress,
  });
}
