/// crop 時に適用するアスペクト比です。
final class ImageCropAspectRatio {
  const ImageCropAspectRatio({required this.ratioX, required this.ratioY});

  /// 横方向の比率です。
  final double ratioX;

  /// 縦方向の比率です。
  final double ratioY;
}

/// 画像前処理の入力条件です。
final class ImageProcessingOptions {
  const ImageProcessingOptions({
    required this.filename,
    required this.contentType,
    required this.maxSizeBytes,
    this.shouldCrop = false,
    this.cropAspectRatio,
    this.maxWidth = 2048,
    this.maxHeight = 2048,
    this.initialQuality = 90,
    this.minQuality = 60,
    this.qualityStep = 10,
  });

  /// 出力候補の元ファイル名です。
  final String filename;

  /// 出力候補の MIME type です。
  final String contentType;

  /// 出力候補として許容する最大 byte size です。
  final int maxSizeBytes;

  /// crop UI を起動するかどうかです。
  final bool shouldCrop;

  /// crop 時の固定アスペクト比です。`null` の場合は自由比率で crop します。
  final ImageCropAspectRatio? cropAspectRatio;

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

/// 画像前処理の現在フェーズです。
enum ImageProcessingPhase {
  /// crop UI を起動中、または crop 操作中です。
  cropping,

  /// EXIF 削除、resize、quality 圧縮中です。
  processing,
}

/// 画像前処理フェーズが変わったときに呼ばれる callback です。
typedef ImageProcessingPhaseChanged = void Function(ImageProcessingPhase phase);

/// 前処理後に upload 候補として扱う画像 file 情報です。
final class ProcessedImageFile {
  const ProcessedImageFile({
    required this.filePath,
    required this.filename,
    required this.contentType,
    required this.sizeBytes,
  });

  /// 前処理後のローカル file path です。
  final String filePath;

  /// 前処理後のファイル名です。
  final String filename;

  /// 前処理後の MIME type です。
  final String contentType;

  /// 前処理後の byte size です。
  final int sizeBytes;
}

/// crop、EXIF 削除、resize、quality 圧縮を行う service です。
abstract interface class ImageProcessingService {
  /// [sourcePath] の画像を [options] に沿って前処理します。
  ///
  /// ユーザーが crop UI をキャンセルした場合は `null` を返します。
  Future<ProcessedImageFile?> process({
    required String sourcePath,
    required ImageProcessingOptions options,
    ImageProcessingPhaseChanged? onPhaseChanged,
  });
}
