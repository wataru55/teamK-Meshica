import 'package:meshica_mobile_app/domain/model/image_upload.dart';
import 'package:meshica_mobile_app/domain/model/profile.dart';
import 'package:meshica_mobile_app/domain/repository_interface/avatar_upload_repository.dart';
import 'package:meshica_mobile_app/domain/usecase/upload_image_with_presigned_post_use_case.dart';

/// avatar 用 create API、S3 direct upload、finalize API を順番に実行する use case です。
final class UploadMyAvatarUseCase {
  const UploadMyAvatarUseCase({
    required AvatarUploadRepository avatarUploadRepository,
    required UploadImageWithPresignedPostUseCase uploadImageUseCase,
  }) : _avatarUploadRepository = avatarUploadRepository,
       _uploadImageUseCase = uploadImageUseCase;

  final AvatarUploadRepository _avatarUploadRepository;
  final UploadImageWithPresignedPostUseCase _uploadImageUseCase;

  /// [candidate] を avatar として upload し、finalize 後の最新プロフィールを返します。
  Future<Profile> execute({
    required ImageUploadCandidate candidate,
    void Function()? onUploadStarted,
    ImageUploadProgressCallback? onProgress,
    void Function()? onFinalizing,
  }) async {
    final presignedPost = await _avatarUploadRepository.createMyAvatarUpload(
      candidate: candidate,
    );

    onUploadStarted?.call();
    await _uploadImageUseCase.execute(
      candidate: candidate,
      presignedPost: presignedPost,
      onProgress: onProgress,
    );

    onFinalizing?.call();
    return _avatarUploadRepository.finalizeMyAvatarUpload(
      objectKey: presignedPost.objectKey,
    );
  }
}
