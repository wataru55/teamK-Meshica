import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/data/service/image_picker_service.dart';
import 'package:meshica_mobile_app/data/service/image_processing_service.dart'
    as image_processing;
import 'package:meshica_mobile_app/domain/model/picked_local_image_file.dart';
import 'package:meshica_mobile_app/domain/repository_interface/local_image_picker_repository.dart';

/// 端末の画像 picker service を domain 契約へ変換する Repository 実装です。
final class LocalImagePickerRepositoryImpl
    implements LocalImagePickerRepository {
  const LocalImagePickerRepositoryImpl(
    this._pickerService,
    this._processingService,
  );

  final ImagePickerService _pickerService;
  final image_processing.ImageProcessingService _processingService;

  @override
  Future<PickedLocalImageFile?> pickImage({
    required LocalImagePickSource source,
  }) async {
    try {
      final pickedImage = await _pickerService.pickImage(
        source: switch (source) {
          LocalImagePickSource.gallery => ImagePickSource.gallery,
          LocalImagePickSource.camera => ImagePickSource.camera,
        },
      );
      if (pickedImage == null) {
        return null;
      }

      return PickedLocalImageFile(
        filePath: pickedImage.filePath,
        filename: pickedImage.filename,
        contentType: pickedImage.contentType,
        sizeBytes: pickedImage.sizeBytes,
      );
    } on AppException {
      rethrow;
    } on Exception catch (exception, stackTrace) {
      throw UnknownDomainException(
        message: 'Failed to pick local image.',
        cause: exception,
        stackTrace: stackTrace,
      );
    }
  }

  @override
  Future<PickedLocalImageFile?> editImage({
    required PickedLocalImageFile image,
    required LocalImageEditOptions options,
    LocalImageEditPhaseChanged? onPhaseChanged,
  }) async {
    try {
      final processedImage = await _processingService.process(
        sourcePath: image.filePath,
        options: image_processing.ImageProcessingOptions(
          filename: image.filename,
          contentType: _resolveProcessingContentType(image),
          maxSizeBytes: options.maxSizeBytes,
          shouldCrop: options.shouldCrop,
          cropAspectRatio: _toDataCropAspectRatio(options.cropAspectRatio),
          maxWidth: options.maxWidth,
          maxHeight: options.maxHeight,
          initialQuality: options.initialQuality,
          minQuality: options.minQuality,
          qualityStep: options.qualityStep,
        ),
        onPhaseChanged: onPhaseChanged == null
            ? null
            : (phase) => onPhaseChanged(_toDomainEditPhase(phase)),
      );
      if (processedImage == null) {
        return null;
      }

      return PickedLocalImageFile(
        filePath: processedImage.filePath,
        filename: processedImage.filename,
        contentType: processedImage.contentType,
        sizeBytes: processedImage.sizeBytes,
      );
    } on AppException {
      rethrow;
    } on Exception catch (exception, stackTrace) {
      throw UnknownDomainException(
        message: 'Failed to edit local image.',
        cause: exception,
        stackTrace: stackTrace,
      );
    }
  }
}

LocalImageEditPhase _toDomainEditPhase(
  image_processing.ImageProcessingPhase phase,
) {
  return switch (phase) {
    image_processing.ImageProcessingPhase.cropping =>
      LocalImageEditPhase.cropping,
    image_processing.ImageProcessingPhase.processing =>
      LocalImageEditPhase.processing,
  };
}

image_processing.ImageCropAspectRatio? _toDataCropAspectRatio(
  LocalImageCropAspectRatio? aspectRatio,
) {
  if (aspectRatio == null) {
    return null;
  }

  return image_processing.ImageCropAspectRatio(
    ratioX: aspectRatio.ratioX,
    ratioY: aspectRatio.ratioY,
  );
}

String _resolveProcessingContentType(PickedLocalImageFile image) {
  final contentType = image.contentType;
  if (contentType != null && _isSupportedContentType(contentType)) {
    return contentType;
  }

  final filename = image.filename.toLowerCase();
  if (filename.endsWith('.png')) {
    return 'image/png';
  }
  if (filename.endsWith('.webp')) {
    return 'image/webp';
  }

  return 'image/jpeg';
}

bool _isSupportedContentType(String contentType) {
  return contentType == 'image/jpeg' ||
      contentType == 'image/png' ||
      contentType == 'image/webp';
}
