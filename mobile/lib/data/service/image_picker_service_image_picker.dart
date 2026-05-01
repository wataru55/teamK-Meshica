import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart' as image_picker;
import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/data/service/image_picker_service.dart';

/// `image_picker` を使って OS picker / camera を起動する service です。
final class ImagePickerPluginService implements ImagePickerService {
  ImagePickerPluginService({image_picker.ImagePicker? picker})
    : _picker = picker ?? image_picker.ImagePicker();

  final image_picker.ImagePicker _picker;

  @override
  Future<PickedImageFile?> pickImage({required ImagePickSource source}) async {
    try {
      final pickedFile = await _picker.pickImage(
        source: switch (source) {
          ImagePickSource.gallery => image_picker.ImageSource.gallery,
          ImagePickSource.camera => image_picker.ImageSource.camera,
        },
      );
      if (pickedFile == null) {
        return null;
      }

      return PickedImageFile(
        filePath: pickedFile.path,
        filename: pickedFile.name,
        contentType: pickedFile.mimeType,
        sizeBytes: await pickedFile.length(),
      );
    } on PlatformException catch (e, st) {
      Error.throwWithStackTrace(
        ImageUploadException(
          reason: ImageUploadFailureReason.processingFailed,
          message: _resolvePlatformExceptionMessage(e),
          cause: e,
          stackTrace: st,
        ),
        st,
      );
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
}

String _resolvePlatformExceptionMessage(PlatformException exception) {
  final message = exception.message?.trim();
  if (message != null && message.isNotEmpty) {
    return message;
  }

  return exception.toString();
}
