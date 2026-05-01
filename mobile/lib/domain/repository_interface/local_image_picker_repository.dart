import 'package:meshica_mobile_app/domain/model/picked_local_image_file.dart';

/// 端末の画像 picker を起動する domain 契約です。
abstract interface class LocalImagePickerRepository {
  /// 指定された [source] から画像を 1 件選択します。
  ///
  /// ユーザーが picker をキャンセルした場合は `null` を返します。
  Future<PickedLocalImageFile?> pickImage({
    required LocalImagePickSource source,
  });

  /// [image] を [options] に沿って編集し、編集後の画像情報を返します。
  ///
  /// ユーザーが編集 UI をキャンセルした場合は `null` を返します。
  Future<PickedLocalImageFile?> editImage({
    required PickedLocalImageFile image,
    required LocalImageEditOptions options,
    LocalImageEditPhaseChanged? onPhaseChanged,
  });
}
