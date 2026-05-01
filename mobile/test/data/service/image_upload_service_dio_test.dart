import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/data/service/image_upload_service_dio.dart';
import 'package:meshica_mobile_app/domain/model/image_upload.dart';

void main() {
  final now = DateTime.utc(2026, 4, 30, 12);
  late Directory tempDir;
  late File imageFile;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('image_upload_service_test');
    imageFile = File('${tempDir.path}/avatar.png')..writeAsBytesSync([1, 2, 3]);
  });

  tearDown(() {
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  group('正常系', () {
    test(
      'backend form fields と file part を含む multipart request を送信する',
      () async {
        final adapter = _RecordingHttpClientAdapter(statusCode: 204);
        final service = _createService(adapter: adapter, now: now);

        await service.upload(
          candidate: _candidate(
            imageFile.path,
            sizeBytes: imageFile.lengthSync(),
          ),
          presignedPost: _presignedPost(now: now),
        );

        final data = adapter.lastOptions?.data;
        expect(
          adapter.lastOptions?.uri,
          Uri.parse('https://example.com/upload'),
        );
        expect(data, isA<FormData>());

        final formData = data! as FormData;
        expect(
          formData.fields.any(
            (entry) =>
                entry.key == 'key' && entry.value == 'users/u1/avatar.png',
          ),
          isTrue,
        );
        expect(formData.files, hasLength(1));
        expect(formData.files.single.key, 'file');
        expect(formData.files.single.value.filename, 'avatar.png');
      },
    );
  });

  group('異常系', () {
    test('content type が backend 返却条件と一致しない場合は S3 upload を開始しない', () async {
      final adapter = _RecordingHttpClientAdapter(statusCode: 204);
      final service = _createService(adapter: adapter, now: now);

      await expectLater(
        service.upload(
          candidate: _candidate(
            imageFile.path,
            contentType: 'image/jpeg',
            sizeBytes: imageFile.lengthSync(),
          ),
          presignedPost: _presignedPost(now: now),
        ),
        throwsA(
          isA<ImageUploadException>().having(
            (error) => error.reason,
            'reason',
            ImageUploadFailureReason.invalidCandidate,
          ),
        ),
      );
      expect(adapter.lastOptions, isNull);
    });

    test('presigned POST が期限切れの場合は S3 upload を開始しない', () async {
      final adapter = _RecordingHttpClientAdapter(statusCode: 204);
      final service = _createService(adapter: adapter, now: now);

      await expectLater(
        service.upload(
          candidate: _candidate(
            imageFile.path,
            sizeBytes: imageFile.lengthSync(),
          ),
          presignedPost: _presignedPost(
            now: now,
            expiresAt: now.subtract(const Duration(seconds: 1)),
          ),
        ),
        throwsA(
          isA<ImageUploadException>().having(
            (error) => error.reason,
            'reason',
            ImageUploadFailureReason.expiredPresignedPost,
          ),
        ),
      );
      expect(adapter.lastOptions, isNull);
    });

    test('S3 が非 2xx を返した場合は s3UploadFailed にする', () async {
      final adapter = _RecordingHttpClientAdapter(statusCode: 403);
      final service = _createService(adapter: adapter, now: now);

      await expectLater(
        service.upload(
          candidate: _candidate(
            imageFile.path,
            sizeBytes: imageFile.lengthSync(),
          ),
          presignedPost: _presignedPost(now: now),
        ),
        throwsA(
          isA<ImageUploadException>().having(
            (error) => error.reason,
            'reason',
            ImageUploadFailureReason.s3UploadFailed,
          ),
        ),
      );
    });

    test('upload 中の接続失敗は NetworkException にする', () async {
      final adapter = _RecordingHttpClientAdapter(
        dioExceptionFactory: (options) => DioException(
          requestOptions: options,
          type: DioExceptionType.connectionError,
          error: const SocketException('network down'),
          message: 'network down',
        ),
      );
      final service = _createService(adapter: adapter, now: now);

      await expectLater(
        service.upload(
          candidate: _candidate(
            imageFile.path,
            sizeBytes: imageFile.lengthSync(),
          ),
          presignedPost: _presignedPost(now: now),
        ),
        throwsA(isA<NetworkException>()),
      );
    });

    test('unknown に包まれた SocketException も NetworkException にする', () async {
      final adapter = _RecordingHttpClientAdapter(
        dioExceptionFactory: (options) => DioException(
          requestOptions: options,
          type: DioExceptionType.unknown,
          error: const SocketException('socket closed'),
          message: 'socket closed',
        ),
      );
      final service = _createService(adapter: adapter, now: now);

      await expectLater(
        service.upload(
          candidate: _candidate(
            imageFile.path,
            sizeBytes: imageFile.lengthSync(),
          ),
          presignedPost: _presignedPost(now: now),
        ),
        throwsA(isA<NetworkException>()),
      );
    });
  });
}

DioImageUploadService _createService({
  required HttpClientAdapter adapter,
  required DateTime now,
}) {
  final dio = Dio()..httpClientAdapter = adapter;
  return DioImageUploadService(dio: dio, now: () => now);
}

ImageUploadCandidate _candidate(
  String filePath, {
  String contentType = 'image/png',
  int sizeBytes = 3,
}) {
  return ImageUploadCandidate(
    filePath: filePath,
    filename: 'avatar.png',
    contentType: contentType,
    sizeBytes: sizeBytes,
  );
}

ImageUploadPresignedPost _presignedPost({
  required DateTime now,
  DateTime? expiresAt,
}) {
  return ImageUploadPresignedPost(
    presignedPostUrl: Uri.parse('https://example.com/upload'),
    formFields: const {'key': 'users/u1/avatar.png'},
    objectKey: 'users/u1/avatar.png',
    expiresAt: expiresAt ?? now.add(const Duration(minutes: 5)),
    maxSizeBytes: 1024,
    allowedContentType: 'image/png',
  );
}

final class _RecordingHttpClientAdapter implements HttpClientAdapter {
  _RecordingHttpClientAdapter({
    this.statusCode = 204,
    this.dioExceptionFactory,
  });

  final int statusCode;
  final DioException Function(RequestOptions options)? dioExceptionFactory;
  RequestOptions? lastOptions;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    lastOptions = options;

    final exceptionFactory = dioExceptionFactory;
    if (exceptionFactory != null) {
      throw exceptionFactory(options);
    }

    if (requestStream != null) {
      await requestStream.drain<void>();
    }

    return ResponseBody.fromString(
      '',
      statusCode,
      headers: const {
        Headers.contentTypeHeader: ['text/plain'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
