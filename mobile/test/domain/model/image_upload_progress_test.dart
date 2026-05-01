import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/domain/model/image_upload.dart';

void main() {
  group('正常系', () {
    test('総 byte 数が分かる場合に ratio を返す', () {
      const progress = ImageUploadProgress(sentBytes: 25, totalBytes: 100);

      expect(progress.ratio, 0.25);
      expect(progress.isIndeterminate, isFalse);
    });

    test('送信済み byte 数が総 byte 数を超えた場合に ratio を 1.0 に丸める', () {
      const progress = ImageUploadProgress(sentBytes: 120, totalBytes: 100);

      expect(progress.ratio, 1.0);
      expect(progress.isIndeterminate, isFalse);
    });

    test('総 byte 数が不明な場合に indeterminate として扱う', () {
      const progress = ImageUploadProgress(sentBytes: 10, totalBytes: 0);

      expect(progress.ratio, isNull);
      expect(progress.isIndeterminate, isTrue);
    });
  });
}
