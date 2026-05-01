import 'package:freezed_annotation/freezed_annotation.dart';

part 'image_upload.freezed.dart';

/// S3 直接画像アップロードの進捗通知です。
typedef ImageUploadProgressCallback =
    void Function(ImageUploadProgress progress);

/// S3 へ直接送信する画像候補です。
@freezed
abstract class ImageUploadCandidate with _$ImageUploadCandidate {
  const factory ImageUploadCandidate({
    required String filePath,
    required String filename,
    required String contentType,
    required int sizeBytes,
  }) = _ImageUploadCandidate;
}

/// backend が払い出した S3 presigned POST 条件です。
@freezed
abstract class ImageUploadPresignedPost with _$ImageUploadPresignedPost {
  const factory ImageUploadPresignedPost({
    required Uri presignedPostUrl,
    required Map<String, String> formFields,
    required String objectKey,
    required DateTime expiresAt,
    required int maxSizeBytes,
    required String allowedContentType,
  }) = _ImageUploadPresignedPost;
}

/// S3 直接画像アップロードの送信進捗です。
@freezed
abstract class ImageUploadProgress with _$ImageUploadProgress {
  const ImageUploadProgress._();

  const factory ImageUploadProgress({
    required int sentBytes,
    required int totalBytes,
  }) = _ImageUploadProgress;

  /// 総 byte 数が分かる場合だけ 0.0 から 1.0 の進捗率を返します。
  double? get ratio {
    if (totalBytes <= 0) {
      return null;
    }

    return (sentBytes / totalBytes).clamp(0, 1).toDouble();
  }

  /// 総 byte 数が不明な進捗かどうかを返します。
  bool get isIndeterminate => totalBytes <= 0;
}
