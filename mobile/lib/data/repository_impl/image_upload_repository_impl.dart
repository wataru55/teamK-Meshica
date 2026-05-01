import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/data/repository_impl/repository_exception_mapper.dart';
import 'package:meshica_mobile_app/data/service/image_upload_service.dart';
import 'package:meshica_mobile_app/domain/model/image_upload.dart';
import 'package:meshica_mobile_app/domain/repository_interface/image_upload_repository.dart';

/// S3 直接画像 upload service を domain 契約へ変換する Repository 実装です。
final class ImageUploadRepositoryImpl implements ImageUploadRepository {
  const ImageUploadRepositoryImpl(this._service);

  final ImageUploadService _service;

  @override
  Future<void> upload({
    required ImageUploadCandidate candidate,
    required ImageUploadPresignedPost presignedPost,
    ImageUploadProgressCallback? onProgress,
  }) async {
    try {
      await _service.upload(
        candidate: candidate,
        presignedPost: presignedPost,
        onProgress: onProgress,
      );
    } on AppException {
      rethrow;
    } on Exception catch (exception, stackTrace) {
      Error.throwWithStackTrace(
        mapRepositoryException(exception, stackTrace),
        stackTrace,
      );
    }
  }
}
