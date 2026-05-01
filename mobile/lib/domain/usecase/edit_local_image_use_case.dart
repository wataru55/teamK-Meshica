import 'package:meshica_mobile_app/domain/model/picked_local_image_file.dart';
import 'package:meshica_mobile_app/domain/repository_interface/local_image_picker_repository.dart';

/// 選択済みローカル画像を編集する use case です。
final class EditLocalImageUseCase {
  const EditLocalImageUseCase(this._repository);

  final LocalImagePickerRepository _repository;

  /// 呼び出し元の任意タイミングで画像編集 UI を起動します。
  Future<PickedLocalImageFile?> execute({
    required PickedLocalImageFile image,
    required LocalImageEditOptions options,
    LocalImageEditPhaseChanged? onPhaseChanged,
  }) {
    return _repository.editImage(
      image: image,
      options: options,
      onPhaseChanged: onPhaseChanged,
    );
  }
}
