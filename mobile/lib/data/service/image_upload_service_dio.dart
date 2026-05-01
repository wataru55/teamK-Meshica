import 'dart:io';

import 'package:dio/dio.dart';
import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/data/service/image_upload_service.dart';
import 'package:meshica_mobile_app/domain/model/image_upload.dart';

/// `dio` を使って S3 presigned POST を実行する画像 upload service です。
final class DioImageUploadService implements ImageUploadService {
  DioImageUploadService({Dio? dio, DateTime Function()? now})
    : _dio = dio ?? Dio(),
      _now = now ?? DateTime.now;

  final Dio _dio;
  final DateTime Function() _now;

  @override
  Future<void> upload({
    required ImageUploadCandidate candidate,
    required ImageUploadPresignedPost presignedPost,
    ImageUploadProgressCallback? onProgress,
  }) async {
    _validateUploadInput(candidate: candidate, presignedPost: presignedPost);

    try {
      final formData = FormData();
      formData.fields.addAll(presignedPost.formFields.entries);
      formData.files.add(
        MapEntry(
          'file',
          await MultipartFile.fromFile(
            candidate.filePath,
            filename: candidate.filename,
          ),
        ),
      );

      final response = await _dio.post<Object?>(
        presignedPost.presignedPostUrl.toString(),
        data: formData,
        options: Options(
          contentType: Headers.multipartFormDataContentType,
          responseType: ResponseType.plain,
          validateStatus: (_) => true,
        ),
        onSendProgress: (sentBytes, totalBytes) {
          onProgress?.call(
            ImageUploadProgress(
              sentBytes: sentBytes,
              totalBytes: totalBytes,
            ),
          );
        },
      );

      final statusCode = response.statusCode;
      if (statusCode == null || statusCode < 200 || statusCode >= 300) {
        throw ImageUploadException(
          reason: ImageUploadFailureReason.s3UploadFailed,
          message:
              's3 image upload failed with status ${statusCode ?? 'unknown'}',
        );
      }
    } on AppException {
      rethrow;
    } on DioException catch (e, st) {
      Error.throwWithStackTrace(_mapDioException(e, st), st);
    } on FileSystemException catch (e, st) {
      Error.throwWithStackTrace(
        ImageUploadException(
          reason: ImageUploadFailureReason.invalidCandidate,
          message: _resolveFileSystemExceptionMessage(e),
          cause: e,
          stackTrace: st,
        ),
        st,
      );
    } on Exception catch (e, st) {
      Error.throwWithStackTrace(
        ImageUploadException(
          reason: ImageUploadFailureReason.s3UploadFailed,
          message: e.toString(),
          cause: e,
          stackTrace: st,
        ),
        st,
      );
    }
  }

  void _validateUploadInput({
    required ImageUploadCandidate candidate,
    required ImageUploadPresignedPost presignedPost,
  }) {
    if (candidate.contentType.trim().isEmpty) {
      throw const ImageUploadException(
        reason: ImageUploadFailureReason.invalidCandidate,
        message: 'image upload content type is empty',
      );
    }
    if (candidate.sizeBytes <= 0) {
      throw const ImageUploadException(
        reason: ImageUploadFailureReason.invalidCandidate,
        message: 'image upload size must be greater than zero',
      );
    }
    if (presignedPost.allowedContentType.trim().isEmpty ||
        candidate.contentType != presignedPost.allowedContentType) {
      throw const ImageUploadException(
        reason: ImageUploadFailureReason.invalidCandidate,
        message: 'image upload content type does not match presigned policy',
      );
    }
    if (presignedPost.maxSizeBytes <= 0 ||
        candidate.sizeBytes > presignedPost.maxSizeBytes) {
      throw const ImageUploadException(
        reason: ImageUploadFailureReason.invalidCandidate,
        message: 'image upload size exceeds presigned policy',
      );
    }
    if (!presignedPost.expiresAt.isAfter(_now())) {
      throw const ImageUploadException(
        reason: ImageUploadFailureReason.expiredPresignedPost,
        message: 'image upload presigned post expired',
      );
    }
  }
}

AppException _mapDioException(DioException exception, StackTrace stackTrace) {
  final message = _resolveDioExceptionMessage(exception);

  if (exception.type == DioExceptionType.unknown &&
      exception.error is SocketException) {
    return NetworkException(
      message: message,
      cause: exception,
      stackTrace: stackTrace,
    );
  }

  return switch (exception.type) {
    DioExceptionType.cancel => RequestCanceledException(
      message: message,
      cause: exception,
      stackTrace: stackTrace,
    ),
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout ||
    DioExceptionType.connectionError ||
    DioExceptionType.badCertificate => NetworkException(
      message: message,
      cause: exception,
      stackTrace: stackTrace,
    ),
    DioExceptionType.badResponse ||
    DioExceptionType.unknown => ImageUploadException(
      reason: ImageUploadFailureReason.s3UploadFailed,
      message: message,
      cause: exception,
      stackTrace: stackTrace,
    ),
  };
}

String _resolveDioExceptionMessage(DioException exception) {
  final message = exception.message?.trim();
  if (message != null && message.isNotEmpty) {
    return message;
  }

  return exception.toString();
}

String _resolveFileSystemExceptionMessage(FileSystemException exception) {
  final message = exception.message.trim();
  return message.isNotEmpty ? message : exception.toString();
}
