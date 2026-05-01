import 'package:meshica_mobile_app/domain/model/image_upload.dart';

/// backend から受け取った presigned POST 条件で S3 へ直接 upload する service です。
abstract interface class ImageUploadService {
  /// [candidate] の画像 binary を S3 に送信します。
  Future<void> upload({
    required ImageUploadCandidate candidate,
    required ImageUploadPresignedPost presignedPost,
    ImageUploadProgressCallback? onProgress,
  });
}
