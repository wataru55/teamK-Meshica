/// 画像 picker の入力元です。
enum ImagePickSource {
  /// 端末の画像ライブラリから選択します。
  gallery,

  /// 端末カメラで撮影します。
  camera,
}

/// picker が返す画像 file 情報です。
final class PickedImageFile {
  const PickedImageFile({
    required this.filePath,
    required this.filename,
    required this.contentType,
    required this.sizeBytes,
  });

  /// picker が返したローカル file path です。
  final String filePath;

  /// picker が返したファイル名です。
  final String filename;

  /// picker が推定した MIME type です。取得できない場合は `null` です。
  final String? contentType;

  /// picker が返した file の byte size です。
  final int sizeBytes;
}

/// OS の画像 picker / camera を起動する service です。
abstract interface class ImagePickerService {
  /// 指定された [source] から画像を 1 件選択します。
  ///
  /// ユーザーが picker をキャンセルした場合は `null` を返します。
  Future<PickedImageFile?> pickImage({required ImagePickSource source});
}
