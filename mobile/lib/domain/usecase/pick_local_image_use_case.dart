import 'package:meshica_mobile_app/domain/model/picked_local_image_file.dart';
import 'package:meshica_mobile_app/domain/repository_interface/local_image_picker_repository.dart';

/// 端末の画像 picker からローカル画像を 1 件選択する use case です。
final class PickLocalImageUseCase {
  const PickLocalImageUseCase(this._repository);

  final LocalImagePickerRepository _repository;

  /// 呼び出し元の任意タイミングで画像 picker を起動します。
  Future<PickedLocalImageFile?> execute({
    required LocalImagePickSource source,
  }) {
    return _repository.pickImage(source: source);
  }
}
