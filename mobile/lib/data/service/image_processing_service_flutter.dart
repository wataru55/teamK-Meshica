import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter_image_compress/flutter_image_compress.dart'
    as image_compress;
import 'package:image_cropper/image_cropper.dart' as image_cropper;
import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/data/service/image_processing_service.dart';

const _imageDecodeTimeout = Duration(seconds: 20);
const _compressAttemptTimeout = Duration(seconds: 30);

/// `image_cropper` と `flutter_image_compress` を使う画像前処理 service です。
final class FlutterImageProcessingService implements ImageProcessingService {
  FlutterImageProcessingService({image_cropper.ImageCropper? imageCropper})
    : _imageCropper = imageCropper ?? image_cropper.ImageCropper();

  static const _maxResizeAttempts = 4;

  final image_cropper.ImageCropper _imageCropper;
  Directory? _lastSuccessfulTempDir;

  @override
  Future<ProcessedImageFile?> process({
    required String sourcePath,
    required ImageProcessingOptions options,
    ImageProcessingPhaseChanged? onPhaseChanged,
  }) async {
    _validateOptions(options);

    try {
      if (options.shouldCrop) {
        onPhaseChanged?.call(ImageProcessingPhase.cropping);
      }
      final croppedPath = await _cropIfNeeded(
        sourcePath: sourcePath,
        options: options,
      );
      if (croppedPath == null) {
        return null;
      }

      onPhaseChanged?.call(ImageProcessingPhase.processing);
      final processedPath = await _compressUntilWithinLimit(
        sourcePath: croppedPath,
        options: options,
      );
      final sizeBytes = await File(processedPath).length();
      if (sizeBytes <= 0 || sizeBytes > options.maxSizeBytes) {
        throw const ImageUploadException(
          reason: ImageUploadFailureReason.processingFailed,
          message: 'processed image does not satisfy upload size policy',
        );
      }

      return ProcessedImageFile(
        filePath: processedPath,
        filename: _resolveOutputFilename(options.filename, options.contentType),
        contentType: options.contentType,
        sizeBytes: sizeBytes,
      );
    } on AppException {
      rethrow;
    } on Exception catch (e, st) {
      Error.throwWithStackTrace(
        ImageUploadException(
          reason: ImageUploadFailureReason.processingFailed,
          message: e.toString(),
          cause: e,
          stackTrace: st,
        ),
        st,
      );
    }
  }

  void _validateOptions(ImageProcessingOptions options) {
    if (options.contentType.trim().isEmpty ||
        !_isSupportedContentType(options.contentType) ||
        options.maxSizeBytes <= 0) {
      throw const ImageUploadException(
        reason: ImageUploadFailureReason.invalidCandidate,
        message: 'image processing options are invalid',
      );
    }
    if (options.maxWidth <= 0 || options.maxHeight <= 0) {
      throw const ImageUploadException(
        reason: ImageUploadFailureReason.invalidCandidate,
        message: 'image processing dimensions are invalid',
      );
    }
    if (options.initialQuality <= 0 ||
        options.minQuality <= 0 ||
        options.qualityStep <= 0 ||
        options.minQuality > options.initialQuality) {
      throw const ImageUploadException(
        reason: ImageUploadFailureReason.invalidCandidate,
        message: 'image processing quality options are invalid',
      );
    }

    final aspectRatio = options.cropAspectRatio;
    if (aspectRatio != null &&
        (aspectRatio.ratioX <= 0 || aspectRatio.ratioY <= 0)) {
      throw const ImageUploadException(
        reason: ImageUploadFailureReason.invalidCandidate,
        message: 'image crop aspect ratio is invalid',
      );
    }
  }

  Future<String?> _cropIfNeeded({
    required String sourcePath,
    required ImageProcessingOptions options,
  }) async {
    if (!options.shouldCrop) {
      return sourcePath;
    }

    final croppedFile = await _imageCropper.cropImage(
      sourcePath: sourcePath,
      maxWidth: options.maxWidth,
      maxHeight: options.maxHeight,
      aspectRatio: _toPluginCropAspectRatio(options.cropAspectRatio),
      compressFormat: _resolveCropperCompressFormat(options.contentType),
      compressQuality: options.initialQuality,
      uiSettings: _cropperUiSettings(options.cropAspectRatio),
    );

    return croppedFile?.path;
  }

  Future<String> _compressUntilWithinLimit({
    required String sourcePath,
    required ImageProcessingOptions options,
  }) async {
    final sourceDimensions = await _readImageDimensions(
      sourcePath,
    ).timeout(_imageDecodeTimeout);
    final tempDir = await Directory.systemTemp.createTemp(
      'meshica_image_upload_',
    );

    try {
      var maxWidth = options.maxWidth;
      var maxHeight = options.maxHeight;

      for (
        var resizeAttempt = 0;
        resizeAttempt < _maxResizeAttempts;
        resizeAttempt += 1
      ) {
        final resizeTarget = _resolveResizeTarget(
          sourceDimensions: sourceDimensions,
          maxWidth: maxWidth,
          maxHeight: maxHeight,
        );

        for (final quality in _qualityCandidates(options)) {
          final targetPath = _createTargetPath(
            tempDir: tempDir,
            contentType: options.contentType,
            resizeAttempt: resizeAttempt,
            quality: quality,
          );
          final result =
              await image_compress.FlutterImageCompress.compressAndGetFile(
                sourcePath,
                targetPath,
                minWidth: resizeTarget.width,
                minHeight: resizeTarget.height,
                quality: quality,
                format: _resolveCompressFormat(options.contentType),
                keepExif: false,
              ).timeout(_compressAttemptTimeout);

          if (result == null) {
            await _tryDeleteFile(targetPath);
            continue;
          }

          final sizeBytes = await result.length();
          if (sizeBytes > 0 && sizeBytes <= options.maxSizeBytes) {
            await _replaceLastSuccessfulTempDir(tempDir);
            return result.path;
          }

          await _tryDeleteFile(result.path);
          if (result.path != targetPath) {
            await _tryDeleteFile(targetPath);
          }
        }

        maxWidth = _nextDimension(maxWidth);
        maxHeight = _nextDimension(maxHeight);
      }

      throw const ImageUploadException(
        reason: ImageUploadFailureReason.processingFailed,
        message: 'image compression did not satisfy upload size policy',
      );
    } on Exception {
      await _tryDeleteDirectory(tempDir);
      rethrow;
    }
  }

  Future<void> _replaceLastSuccessfulTempDir(Directory tempDir) async {
    final previousTempDir = _lastSuccessfulTempDir;
    _lastSuccessfulTempDir = tempDir;

    if (previousTempDir != null && previousTempDir.path != tempDir.path) {
      await _tryDeleteDirectory(previousTempDir);
    }
  }
}

final class _ImageDimensions {
  const _ImageDimensions({required this.width, required this.height});

  final int width;
  final int height;
}

Future<_ImageDimensions> _readImageDimensions(String sourcePath) async {
  final bytes = await File(sourcePath).readAsBytes();
  final codec = await ui.instantiateImageCodec(bytes);
  try {
    final frame = await codec.getNextFrame();
    final image = frame.image;
    try {
      return _ImageDimensions(width: image.width, height: image.height);
    } finally {
      image.dispose();
    }
  } finally {
    codec.dispose();
  }
}

_ImageDimensions _resolveResizeTarget({
  required _ImageDimensions sourceDimensions,
  required int maxWidth,
  required int maxHeight,
}) {
  final widthScale = maxWidth / sourceDimensions.width;
  final heightScale = maxHeight / sourceDimensions.height;
  final scale = math.min(1.0, math.min(widthScale, heightScale));

  return _ImageDimensions(
    width: math.max(1, (sourceDimensions.width * scale).round()),
    height: math.max(1, (sourceDimensions.height * scale).round()),
  );
}

Iterable<int> _qualityCandidates(ImageProcessingOptions options) sync* {
  var quality = options.initialQuality;
  while (quality > options.minQuality) {
    yield quality;
    quality -= options.qualityStep;
  }

  yield options.minQuality;
}

image_cropper.CropAspectRatio? _toPluginCropAspectRatio(
  ImageCropAspectRatio? aspectRatio,
) {
  if (aspectRatio == null) {
    return null;
  }

  return image_cropper.CropAspectRatio(
    ratioX: aspectRatio.ratioX,
    ratioY: aspectRatio.ratioY,
  );
}

List<image_cropper.PlatformUiSettings> _cropperUiSettings(
  ImageCropAspectRatio? aspectRatio,
) {
  final hasFixedAspectRatio = aspectRatio != null;

  return [
    image_cropper.AndroidUiSettings(
      lockAspectRatio: hasFixedAspectRatio,
      hideBottomControls: false,
      initAspectRatio: image_cropper.CropAspectRatioPreset.original,
    ),
    image_cropper.IOSUiSettings(
      aspectRatioLockEnabled: hasFixedAspectRatio,
      aspectRatioPickerButtonHidden: hasFixedAspectRatio,
      resetButtonHidden: false,
      rotateButtonsHidden: false,
    ),
  ];
}

image_cropper.ImageCompressFormat _resolveCropperCompressFormat(
  String contentType,
) {
  if (contentType == 'image/png') {
    return image_cropper.ImageCompressFormat.png;
  }

  return image_cropper.ImageCompressFormat.jpg;
}

String _createTargetPath({
  required Directory tempDir,
  required String contentType,
  required int resizeAttempt,
  required int quality,
}) {
  final extension = _resolveExtension(contentType);
  final timestamp = DateTime.now().microsecondsSinceEpoch;

  return '${tempDir.path}${Platform.pathSeparator}processed_${timestamp}_${resizeAttempt}_$quality.$extension';
}

Future<void> _tryDeleteFile(String path) async {
  try {
    final file = File(path);
    if (await file.exists()) {
      await file.delete();
    }
  } on FileSystemException {
    return;
  }
}

Future<void> _tryDeleteDirectory(Directory directory) async {
  try {
    if (await directory.exists()) {
      await directory.delete(recursive: true);
    }
  } on FileSystemException {
    return;
  }
}

int _nextDimension(int current) {
  final next = (current * 0.8).round();
  return next < 1 ? 1 : next;
}

image_compress.CompressFormat _resolveCompressFormat(String contentType) {
  return switch (contentType) {
    'image/png' => image_compress.CompressFormat.png,
    'image/webp' => image_compress.CompressFormat.webp,
    _ => image_compress.CompressFormat.jpeg,
  };
}

String _resolveOutputFilename(String filename, String contentType) {
  final basename = filename.contains('.')
      ? filename.substring(0, filename.lastIndexOf('.'))
      : filename;

  return '$basename.${_resolveExtension(contentType)}';
}

String _resolveExtension(String contentType) {
  return switch (contentType) {
    'image/png' => 'png',
    'image/webp' => 'webp',
    _ => 'jpg',
  };
}

bool _isSupportedContentType(String contentType) {
  return contentType == 'image/jpeg' ||
      contentType == 'image/png' ||
      contentType == 'image/webp';
}
