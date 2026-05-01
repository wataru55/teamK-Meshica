import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_image_compress/flutter_image_compress.dart'
    as image_compress;
import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/data/service/image_processing_service.dart';
import 'package:meshica_mobile_app/data/service/image_processing_service_flutter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('正常系', () {
    test('片軸だけ上限を超える画像も最大寸法内へ縮小する', () async {
      final fakePlatform = _FakeImageCompressPlatform(
        outputSizeForQuality: (_) => 3,
      );
      _useFakeImageCompressPlatform(fakePlatform);
      final sourceFile = await _createPngFile(width: 100, height: 400);
      final service = FlutterImageProcessingService();

      final image = (await service.process(
        sourcePath: sourceFile.path,
        options: const ImageProcessingOptions(
          filename: 'avatar.png',
          contentType: 'image/png',
          maxSizeBytes: 5,
          maxWidth: 204,
          maxHeight: 204,
        ),
      ))!;
      _deleteParentDirectoryOnTearDown(image.filePath);

      expect(image.sizeBytes, 3);
      expect(fakePlatform.calls, hasLength(1));
      expect(fakePlatform.calls.single.minWidth, 51);
      expect(fakePlatform.calls.single.minHeight, 204);
    });

    test('qualityStep で割り切れない場合も minQuality を試す', () async {
      final fakePlatform = _FakeImageCompressPlatform(
        outputSizeForQuality: (quality) => quality == 60 ? 3 : 10,
      );
      _useFakeImageCompressPlatform(fakePlatform);
      final sourceFile = await _createPngFile(width: 100, height: 100);
      final service = FlutterImageProcessingService();

      final image = (await service.process(
        sourcePath: sourceFile.path,
        options: const ImageProcessingOptions(
          filename: 'avatar.png',
          contentType: 'image/png',
          maxSizeBytes: 5,
          maxWidth: 100,
          maxHeight: 100,
          initialQuality: 95,
          minQuality: 60,
          qualityStep: 20,
        ),
      ))!;
      _deleteParentDirectoryOnTearDown(image.filePath);

      expect(image.sizeBytes, 3);
      expect(fakePlatform.calls.map((call) => call.quality), [95, 75, 60]);
    });

    test('再試行時は同じ一時ディレクトリを使い失敗候補を削除する', () async {
      final fakePlatform = _FakeImageCompressPlatform(
        outputSizeForQuality: (quality) => quality == 70 ? 3 : 10,
      );
      _useFakeImageCompressPlatform(fakePlatform);
      final sourceFile = await _createPngFile(width: 100, height: 100);
      final service = FlutterImageProcessingService();

      final image = (await service.process(
        sourcePath: sourceFile.path,
        options: const ImageProcessingOptions(
          filename: 'avatar.png',
          contentType: 'image/png',
          maxSizeBytes: 5,
          maxWidth: 100,
          maxHeight: 100,
        ),
      ))!;
      _deleteParentDirectoryOnTearDown(image.filePath);

      final targetPaths = fakePlatform.calls.map((call) => call.targetPath);
      final targetDirectories = targetPaths
          .map((path) => File(path).parent.path)
          .toSet();
      expect(targetDirectories, hasLength(1));

      expect(fakePlatform.calls.map((call) => call.quality), [90, 80, 70]);
      expect(await File(fakePlatform.calls[0].targetPath).exists(), isFalse);
      expect(await File(fakePlatform.calls[1].targetPath).exists(), isFalse);
      expect(await File(fakePlatform.calls[2].targetPath).exists(), isTrue);
      expect(image.filePath, fakePlatform.calls[2].targetPath);
    });

    test('次の成功時に前回成功出力の一時ディレクトリを削除する', () async {
      final fakePlatform = _FakeImageCompressPlatform(
        outputSizeForQuality: (_) => 3,
      );
      _useFakeImageCompressPlatform(fakePlatform);
      final sourceFile = await _createPngFile(width: 100, height: 100);
      final service = FlutterImageProcessingService();

      final firstImage = (await service.process(
        sourcePath: sourceFile.path,
        options: const ImageProcessingOptions(
          filename: 'avatar.png',
          contentType: 'image/png',
          maxSizeBytes: 5,
          maxWidth: 100,
          maxHeight: 100,
        ),
      ))!;
      final firstTempDir = File(firstImage.filePath).parent;

      final secondImage = (await service.process(
        sourcePath: sourceFile.path,
        options: const ImageProcessingOptions(
          filename: 'avatar.png',
          contentType: 'image/png',
          maxSizeBytes: 5,
          maxWidth: 100,
          maxHeight: 100,
        ),
      ))!;
      _deleteParentDirectoryOnTearDown(secondImage.filePath);

      expect(await firstTempDir.exists(), isFalse);
      expect(await File(secondImage.filePath).exists(), isTrue);
    });
  });

  group('異常系', () {
    test('maxSizeBytes が 0 以下なら前処理を開始しない', () async {
      final service = FlutterImageProcessingService();

      await expectLater(
        service.process(
          sourcePath: '/tmp/avatar.png',
          options: const ImageProcessingOptions(
            filename: 'avatar.png',
            contentType: 'image/png',
            maxSizeBytes: 0,
          ),
        ),
        throwsA(
          isA<ImageUploadException>().having(
            (error) => error.reason,
            'reason',
            ImageUploadFailureReason.invalidCandidate,
          ),
        ),
      );
    });

    test('crop aspect ratio が 0 以下なら前処理を開始しない', () async {
      final service = FlutterImageProcessingService();

      await expectLater(
        service.process(
          sourcePath: '/tmp/avatar.png',
          options: const ImageProcessingOptions(
            filename: 'avatar.png',
            contentType: 'image/png',
            maxSizeBytes: 1024,
            cropAspectRatio: ImageCropAspectRatio(ratioX: 1, ratioY: 0),
          ),
        ),
        throwsA(
          isA<ImageUploadException>().having(
            (error) => error.reason,
            'reason',
            ImageUploadFailureReason.invalidCandidate,
          ),
        ),
      );
    });

    test('未対応の content type なら前処理を開始しない', () async {
      final service = FlutterImageProcessingService();

      await expectLater(
        service.process(
          sourcePath: '/tmp/avatar.gif',
          options: const ImageProcessingOptions(
            filename: 'avatar.gif',
            contentType: 'image/gif',
            maxSizeBytes: 1024,
          ),
        ),
        throwsA(
          isA<ImageUploadException>().having(
            (error) => error.reason,
            'reason',
            ImageUploadFailureReason.invalidCandidate,
          ),
        ),
      );
    });

    test('全試行で上限超過した場合は一時ディレクトリを削除する', () async {
      final fakePlatform = _FakeImageCompressPlatform(
        outputSizeForQuality: (_) => 10,
      );
      _useFakeImageCompressPlatform(fakePlatform);
      final sourceFile = await _createPngFile(width: 100, height: 100);
      final service = FlutterImageProcessingService();

      await expectLater(
        service.process(
          sourcePath: sourceFile.path,
          options: const ImageProcessingOptions(
            filename: 'avatar.png',
            contentType: 'image/png',
            maxSizeBytes: 5,
            maxWidth: 100,
            maxHeight: 100,
          ),
        ),
        throwsA(
          isA<ImageUploadException>().having(
            (error) => error.reason,
            'reason',
            ImageUploadFailureReason.processingFailed,
          ),
        ),
      );

      final targetDirectories = fakePlatform.calls
          .map((call) => File(call.targetPath).parent.path)
          .toSet();
      addTearDown(() async {
        for (final path in targetDirectories) {
          final directory = Directory(path);
          if (await directory.exists()) {
            await directory.delete(recursive: true);
          }
        }
      });

      expect(fakePlatform.calls, isNotEmpty);
      expect(targetDirectories, hasLength(1));
      expect(await Directory(targetDirectories.single).exists(), isFalse);
    });
  });
}

void _useFakeImageCompressPlatform(_FakeImageCompressPlatform fakePlatform) {
  final originalPlatform = image_compress.FlutterImageCompressPlatform.instance;
  image_compress.FlutterImageCompressPlatform.instance = fakePlatform;
  addTearDown(() {
    image_compress.FlutterImageCompressPlatform.instance = originalPlatform;
  });
}

void _deleteParentDirectoryOnTearDown(String filePath) {
  final tempDir = File(filePath).parent;
  addTearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });
}

Future<File> _createPngFile({required int width, required int height}) async {
  final tempDir = await Directory.systemTemp.createTemp(
    'image_processing_service_test_',
  );
  addTearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  canvas.drawRect(
    ui.Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
    ui.Paint()..color = const ui.Color(0xFFFFFFFF),
  );
  final picture = recorder.endRecording();
  try {
    final image = await picture.toImage(width, height);
    try {
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      final file = File('${tempDir.path}${Platform.pathSeparator}source.png');
      await file.writeAsBytes(byteData!.buffer.asUint8List(), flush: true);
      return file;
    } finally {
      image.dispose();
    }
  } finally {
    picture.dispose();
  }
}

final class _CompressionCall {
  const _CompressionCall({
    required this.targetPath,
    required this.minWidth,
    required this.minHeight,
    required this.quality,
  });

  final String targetPath;
  final int minWidth;
  final int minHeight;
  final int quality;
}

final class _FakeImageCompressPlatform
    extends image_compress.FlutterImageCompressPlatform {
  _FakeImageCompressPlatform({required this.outputSizeForQuality});

  final int Function(int quality) outputSizeForQuality;
  final List<_CompressionCall> calls = [];

  @override
  Future<image_compress.XFile?> compressAndGetFile(
    String path,
    String targetPath, {
    int minWidth = 1920,
    int minHeight = 1080,
    int inSampleSize = 1,
    int quality = 95,
    int rotate = 0,
    bool autoCorrectionAngle = true,
    image_compress.CompressFormat format = image_compress.CompressFormat.jpeg,
    bool keepExif = false,
    int numberOfRetries = 5,
  }) async {
    calls.add(
      _CompressionCall(
        targetPath: targetPath,
        minWidth: minWidth,
        minHeight: minHeight,
        quality: quality,
      ),
    );
    await File(targetPath).writeAsBytes(
      List<int>.filled(outputSizeForQuality(quality), 1),
      flush: true,
    );
    return image_compress.XFile(targetPath);
  }

  @override
  Future<Uint8List?> compressAssetImage(
    String assetName, {
    int minWidth = 1920,
    int minHeight = 1080,
    int quality = 95,
    int rotate = 0,
    bool autoCorrectionAngle = true,
    image_compress.CompressFormat format = image_compress.CompressFormat.jpeg,
    bool keepExif = false,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<Uint8List?> compressWithFile(
    String path, {
    int minWidth = 1920,
    int minHeight = 1080,
    int inSampleSize = 1,
    int quality = 95,
    int rotate = 0,
    bool autoCorrectionAngle = true,
    image_compress.CompressFormat format = image_compress.CompressFormat.jpeg,
    bool keepExif = false,
    int numberOfRetries = 5,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<Uint8List> compressWithList(
    Uint8List image, {
    int minWidth = 1920,
    int minHeight = 1080,
    int quality = 95,
    int rotate = 0,
    int inSampleSize = 1,
    bool autoCorrectionAngle = true,
    image_compress.CompressFormat format = image_compress.CompressFormat.jpeg,
    bool keepExif = false,
  }) {
    throw UnimplementedError();
  }

  @override
  image_compress.FlutterImageCompressValidator get validator =>
      throw UnimplementedError();

  @override
  void ignoreCheckSupportPlatform(bool bool) {}

  @override
  Future<void> showNativeLog(bool value) async {}
}
