import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/data/repository_impl/local_image_picker_repository_impl.dart';
import 'package:meshica_mobile_app/data/service/image_picker_service.dart';
import 'package:meshica_mobile_app/data/service/image_processing_service.dart';
import 'package:meshica_mobile_app/domain/model/picked_local_image_file.dart';

void main() {
  group('正常系', () {
    test('画像選択結果を domain model に変換して返す', () async {
      final service = _FakeImagePickerService(
        result: const PickedImageFile(
          filePath: '/tmp/sample.jpg',
          filename: 'sample.jpg',
          contentType: 'image/jpeg',
          sizeBytes: 1234,
        ),
      );
      final repository = LocalImagePickerRepositoryImpl(
        service,
        _FakeImageProcessingService(),
      );

      final image = await repository.pickImage(
        source: LocalImagePickSource.gallery,
      );

      expect(service.lastSource, ImagePickSource.gallery);
      expect(image?.filePath, '/tmp/sample.jpg');
      expect(image?.filename, 'sample.jpg');
      expect(image?.contentType, 'image/jpeg');
      expect(image?.sizeBytes, 1234);
    });

    test('picker キャンセル時に null を返す', () async {
      final repository = LocalImagePickerRepositoryImpl(
        _FakeImagePickerService(),
        _FakeImageProcessingService(),
      );

      final image = await repository.pickImage(
        source: LocalImagePickSource.gallery,
      );

      expect(image, isNull);
    });

    test('camera 指定時は camera picker を起動する', () async {
      final service = _FakeImagePickerService(
        result: const PickedImageFile(
          filePath: '/tmp/camera.jpg',
          filename: 'camera.jpg',
          contentType: 'image/jpeg',
          sizeBytes: 1234,
        ),
      );
      final repository = LocalImagePickerRepositoryImpl(
        service,
        _FakeImageProcessingService(),
      );

      await repository.pickImage(source: LocalImagePickSource.camera);

      expect(service.lastSource, ImagePickSource.camera);
    });

    test('編集結果を domain model に変換して返す', () async {
      final processingService = _FakeImageProcessingService(
        phases: const [
          ImageProcessingPhase.cropping,
          ImageProcessingPhase.processing,
        ],
        result: const ProcessedImageFile(
          filePath: '/tmp/edited.jpg',
          filename: 'sample.jpg',
          contentType: 'image/jpeg',
          sizeBytes: 2048,
        ),
      );
      final repository = LocalImagePickerRepositoryImpl(
        _FakeImagePickerService(),
        processingService,
      );
      final phases = <LocalImageEditPhase>[];

      final image = await repository.editImage(
        image: const PickedLocalImageFile(
          filePath: '/tmp/sample.heic',
          filename: 'sample.heic',
          contentType: 'image/heic',
          sizeBytes: 4096,
        ),
        options: const LocalImageEditOptions(
          maxSizeBytes: 5 * 1024 * 1024,
          shouldCrop: true,
        ),
        onPhaseChanged: phases.add,
      );

      expect(processingService.lastSourcePath, '/tmp/sample.heic');
      expect(processingService.lastOptions?.contentType, 'image/jpeg');
      expect(processingService.lastOptions?.maxSizeBytes, 5 * 1024 * 1024);
      expect(processingService.lastOptions?.shouldCrop, isTrue);
      expect(processingService.lastOptions?.cropAspectRatio, isNull);
      expect(image?.filePath, '/tmp/edited.jpg');
      expect(image?.filename, 'sample.jpg');
      expect(image?.contentType, 'image/jpeg');
      expect(image?.sizeBytes, 2048);
      expect(phases, [
        LocalImageEditPhase.cropping,
        LocalImageEditPhase.processing,
      ]);
    });

    test('編集キャンセル時に null を返す', () async {
      final repository = LocalImagePickerRepositoryImpl(
        _FakeImagePickerService(),
        _FakeImageProcessingService(),
      );

      final image = await repository.editImage(
        image: const PickedLocalImageFile(
          filePath: '/tmp/sample.jpg',
          filename: 'sample.jpg',
          contentType: 'image/jpeg',
          sizeBytes: 1234,
        ),
        options: const LocalImageEditOptions(maxSizeBytes: 5 * 1024 * 1024),
      );

      expect(image, isNull);
    });
  });

  group('異常系', () {
    test('未知例外を UnknownDomainException に変換する', () async {
      final repository = LocalImagePickerRepositoryImpl(
        _FakeImagePickerService(error: Exception('picker failed')),
        _FakeImageProcessingService(),
      );

      await expectLater(
        repository.pickImage(source: LocalImagePickSource.gallery),
        throwsA(isA<UnknownDomainException>()),
      );
    });

    test('編集時の未知例外を UnknownDomainException に変換する', () async {
      final repository = LocalImagePickerRepositoryImpl(
        _FakeImagePickerService(),
        _FakeImageProcessingService(error: Exception('processing failed')),
      );

      await expectLater(
        repository.editImage(
          image: const PickedLocalImageFile(
            filePath: '/tmp/sample.jpg',
            filename: 'sample.jpg',
            contentType: 'image/jpeg',
            sizeBytes: 1234,
          ),
          options: const LocalImageEditOptions(maxSizeBytes: 5 * 1024 * 1024),
        ),
        throwsA(isA<UnknownDomainException>()),
      );
    });
  });
}

final class _FakeImagePickerService implements ImagePickerService {
  _FakeImagePickerService({this.result, this.error});

  final PickedImageFile? result;
  final Exception? error;
  ImagePickSource? lastSource;

  @override
  Future<PickedImageFile?> pickImage({required ImagePickSource source}) async {
    lastSource = source;

    final error = this.error;
    if (error != null) {
      throw error;
    }

    return result;
  }
}

final class _FakeImageProcessingService implements ImageProcessingService {
  _FakeImageProcessingService({
    this.result,
    this.error,
    this.phases = const [],
  });

  final ProcessedImageFile? result;
  final Exception? error;
  final List<ImageProcessingPhase> phases;
  String? lastSourcePath;
  ImageProcessingOptions? lastOptions;

  @override
  Future<ProcessedImageFile?> process({
    required String sourcePath,
    required ImageProcessingOptions options,
    ImageProcessingPhaseChanged? onPhaseChanged,
  }) async {
    lastSourcePath = sourcePath;
    lastOptions = options;

    if (onPhaseChanged != null) {
      phases.forEach(onPhaseChanged);
    }

    final error = this.error;
    if (error != null) {
      throw error;
    }

    return result;
  }
}
