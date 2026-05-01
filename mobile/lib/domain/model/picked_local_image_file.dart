/// 画像 picker の入力元です。
enum LocalImagePickSource {
  /// 端末の画像ライブラリから選択します。
  gallery,

  /// 端末カメラで撮影します。
  camera,
}

/// ローカル画像編集時に適用する crop 比率です。
final class LocalImageCropAspectRatio {
  const LocalImageCropAspectRatio({required this.ratioX, required this.ratioY});

  /// 横方向の比率です。
  final double ratioX;

  /// 縦方向の比率です。
  final double ratioY;
}

/// ローカル画像編集時に適用する前処理条件です。
final class LocalImageEditOptions {
  const LocalImageEditOptions({
    required this.maxSizeBytes,
    this.shouldCrop = false,
    this.cropAspectRatio,
    this.maxWidth = 2048,
    this.maxHeight = 2048,
    this.initialQuality = 90,
    this.minQuality = 60,
    this.qualityStep = 10,
  });

  /// 出力候補として許容する最大 byte size です。
  final int maxSizeBytes;

  /// crop UI を起動するかどうかです。
  final bool shouldCrop;

  /// crop 時の固定アスペクト比です。`null` の場合は自由比率で crop します。
  final LocalImageCropAspectRatio? cropAspectRatio;

  /// 初回圧縮時の最大幅です。2048px は mobile 表示品質を保ちつつ upload 上限へ収めるための初期値です。
  final int maxWidth;

  /// 初回圧縮時の最大高さです。2048px は縦長画像でも過剰な pixel 数を避けるための初期値です。
  final int maxHeight;

  /// 初回圧縮時の quality です。90 は最初の試行で画質劣化を抑えるための初期値です。
  final int initialQuality;

  /// quality を下げる下限です。60 は avatar 用途で画質劣化を許容しすぎないための下限です。
  final int minQuality;

  /// 再試行ごとに下げる quality 幅です。10 は試行回数と圧縮粒度のバランスを取るための幅です。
  final int qualityStep;
}

/// ローカル画像編集の現在フェーズです。
enum LocalImageEditPhase {
  /// crop UI を起動中、または crop 操作中です。
  cropping,

  /// EXIF 削除、resize、quality 圧縮中です。
  processing,
}

/// ローカル画像編集フェーズが変わったときに呼ばれる callback です。
typedef LocalImageEditPhaseChanged = void Function(LocalImageEditPhase phase);

/// picker が返すローカル画像 file 情報です。
final class PickedLocalImageFile {
  const PickedLocalImageFile({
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
