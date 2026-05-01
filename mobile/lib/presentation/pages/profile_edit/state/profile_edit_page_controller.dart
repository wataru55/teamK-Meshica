import 'package:meshica_mobile_app/core/exception/app_exception.dart';
import 'package:meshica_mobile_app/domain/model/image_upload.dart';
import 'package:meshica_mobile_app/domain/model/picked_local_image_file.dart';
import 'package:meshica_mobile_app/domain/model/profile.dart';
import 'package:meshica_mobile_app/domain/usecase/providers.dart';
import 'package:meshica_mobile_app/presentation/pages/profile_edit/state/profile_edit_page_state.dart';
import 'package:meshica_mobile_app/presentation/shared/error_message/resolve_error_message.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'profile_edit_page_controller.g.dart';

const _avatarImageEditOptions = LocalImageEditOptions(
  maxSizeBytes: 5 * 1024 * 1024,
  shouldCrop: true,
);
const _cameraEditLaunchDelay = Duration(milliseconds: 700);

/// `ProfileEditPage` の初期ロードと保存処理を扱う controller です。
@riverpod
class ProfileEditPageController extends _$ProfileEditPageController {
  @override
  Future<ProfileEditPageState> build({required Profile initialProfile}) async {
    return ProfileEditPageState(profile: initialProfile);
  }

  /// 編集開始時のプロフィールへ戻します。
  void refresh() {
    state = AsyncValue.data(ProfileEditPageState(profile: initialProfile));
  }

  /// 変更された入力値だけを使ってプロフィールを更新します。
  Future<Profile?> save({required String name, required String bio}) async {
    final currentState = state.asData?.value;
    if (currentState == null ||
        currentState.isSubmitting ||
        currentState.isAvatarUploadInProgress) {
      return null;
    }
    if (name.trim().isEmpty) {
      return null;
    }

    final input = _buildUpdateInput(
      initialProfile: currentState.profile,
      name: name,
      bio: bio,
    );
    if (!input.hasChanges) {
      return currentState.profile;
    }

    state = AsyncValue.data(
      currentState.copyWith(
        isSubmitting: true,
        clearSubmissionErrorMessage: true,
      ),
    );

    try {
      final updatedProfile = await ref
          .read(updateMyProfileUseCaseProvider)
          .execute(input);

      state = AsyncValue.data(ProfileEditPageState(profile: updatedProfile));
      return updatedProfile;
    } on Exception catch (error) {
      state = AsyncValue.data(
        currentState.copyWith(
          isSubmitting: false,
          submissionErrorMessage: resolveErrorMessage(error),
        ),
      );
      return null;
    }
  }

  /// 指定された [source] から avatar 画像を選び、S3 upload と finalize を実行します。
  Future<Profile?> uploadAvatar({required LocalImagePickSource source}) async {
    final currentState = state.asData?.value;
    if (currentState == null ||
        currentState.isSubmitting ||
        currentState.isAvatarUploadInProgress) {
      return null;
    }

    _setAvatarState(
      currentState.copyWith(
        avatarUploadStatus: ProfileAvatarUploadStatus.picking,
        clearAvatarUploadProgress: true,
        clearAvatarUploadErrorMessage: true,
      ),
    );

    try {
      final pickedImage = await ref
          .read(pickLocalImageUseCaseProvider)
          .execute(source: source);
      if (!ref.mounted) {
        return null;
      }
      if (pickedImage == null) {
        _setAvatarState(
          _currentStateOr(currentState).copyWith(
            avatarUploadStatus: ProfileAvatarUploadStatus.canceled,
            clearAvatarUploadProgress: true,
            clearAvatarUploadErrorMessage: true,
          ),
        );
        return null;
      }

      await _waitBeforeEditingIfNeeded(source);
      if (!ref.mounted) {
        return null;
      }

      final editedImage = await ref
          .read(editLocalImageUseCaseProvider)
          .execute(
            image: pickedImage,
            options: _avatarImageEditOptions,
            onPhaseChanged: (phase) {
              if (!ref.mounted) {
                return;
              }

              _setAvatarState(
                _currentStateOr(currentState).copyWith(
                  avatarUploadStatus: _toAvatarUploadStatus(phase),
                  clearAvatarUploadProgress: true,
                  clearAvatarUploadErrorMessage: true,
                ),
              );
            },
          );
      if (!ref.mounted) {
        return null;
      }
      if (editedImage == null) {
        _setAvatarState(
          _currentStateOr(currentState).copyWith(
            avatarUploadStatus: ProfileAvatarUploadStatus.canceled,
            clearAvatarUploadProgress: true,
            clearAvatarUploadErrorMessage: true,
          ),
        );
        return null;
      }

      _setAvatarState(
        _currentStateOr(currentState).copyWith(
          avatarUploadStatus: ProfileAvatarUploadStatus.preparing,
          clearAvatarUploadProgress: true,
          clearAvatarUploadErrorMessage: true,
        ),
      );

      final updatedProfile = await ref
          .read(uploadMyAvatarUseCaseProvider)
          .execute(
            candidate: _toImageUploadCandidate(editedImage),
            onUploadStarted: () {
              if (!ref.mounted) {
                return;
              }
              _setAvatarState(
                _currentStateOr(currentState).copyWith(
                  avatarUploadStatus: ProfileAvatarUploadStatus.uploading,
                  clearAvatarUploadProgress: true,
                  clearAvatarUploadErrorMessage: true,
                ),
              );
            },
            onProgress: (progress) {
              if (!ref.mounted) {
                return;
              }
              _setAvatarState(
                _currentStateOr(currentState).copyWith(
                  avatarUploadStatus: ProfileAvatarUploadStatus.uploading,
                  avatarUploadProgress: progress,
                  clearAvatarUploadErrorMessage: true,
                ),
              );
            },
            onFinalizing: () {
              if (!ref.mounted) {
                return;
              }
              _setAvatarState(
                _currentStateOr(currentState).copyWith(
                  avatarUploadStatus: ProfileAvatarUploadStatus.finalizing,
                  clearAvatarUploadErrorMessage: true,
                ),
              );
            },
          );
      if (!ref.mounted) {
        return null;
      }

      _setAvatarState(
        _currentStateOr(currentState).copyWith(
          profile: updatedProfile,
          avatarUploadStatus: ProfileAvatarUploadStatus.success,
          clearAvatarUploadProgress: true,
          clearAvatarUploadErrorMessage: true,
        ),
      );
      return updatedProfile;
    } on RequestCanceledException {
      if (!ref.mounted) {
        return null;
      }
      _setAvatarState(
        _currentStateOr(currentState).copyWith(
          avatarUploadStatus: ProfileAvatarUploadStatus.canceled,
          clearAvatarUploadProgress: true,
          clearAvatarUploadErrorMessage: true,
        ),
      );
      return null;
    } on Exception catch (error) {
      if (!ref.mounted) {
        return null;
      }
      _setAvatarState(
        _currentStateOr(currentState).copyWith(
          avatarUploadStatus: ProfileAvatarUploadStatus.failure,
          clearAvatarUploadProgress: true,
          avatarUploadErrorMessage: resolveErrorMessage(error),
        ),
      );
      return null;
    }
  }

  /// 保存エラーのインライン表示をクリアします。
  void clearSubmissionError() {
    final currentState = state.asData?.value;
    if (currentState == null || currentState.submissionErrorMessage == null) {
      return;
    }

    state = AsyncValue.data(
      currentState.copyWith(clearSubmissionErrorMessage: true),
    );
  }

  ProfileUpdateInput _buildUpdateInput({
    required Profile initialProfile,
    required String name,
    required String bio,
  }) {
    final initialBio = initialProfile.bio ?? '';

    return ProfileUpdateInput(
      name: name == initialProfile.name ? null : name,
      bio: bio == initialBio ? null : bio,
    );
  }

  ImageUploadCandidate _toImageUploadCandidate(PickedLocalImageFile image) {
    final contentType = image.contentType;
    if (contentType == null || contentType.trim().isEmpty) {
      throw const ImageUploadException(
        reason: ImageUploadFailureReason.invalidCandidate,
        message: 'avatar upload content type is empty',
      );
    }

    return ImageUploadCandidate(
      filePath: image.filePath,
      filename: image.filename,
      contentType: contentType,
      sizeBytes: image.sizeBytes,
    );
  }

  ProfileEditPageState _currentStateOr(ProfileEditPageState fallback) {
    return state.asData?.value ?? fallback;
  }

  void _setAvatarState(ProfileEditPageState nextState) {
    if (!ref.mounted) {
      return;
    }

    state = AsyncValue.data(nextState);
  }

  Future<void> _waitBeforeEditingIfNeeded(LocalImagePickSource source) {
    if (source != LocalImagePickSource.camera) {
      return Future.value();
    }

    // image_picker の camera は dismiss 完了前に Future が返る platform があるため、
    // cropper の native presentation と競合しないよう少し待ってから編集 UI を出す。
    return Future<void>.delayed(_cameraEditLaunchDelay);
  }
}

ProfileAvatarUploadStatus _toAvatarUploadStatus(LocalImageEditPhase phase) {
  return switch (phase) {
    LocalImageEditPhase.cropping => ProfileAvatarUploadStatus.cropping,
    LocalImageEditPhase.processing => ProfileAvatarUploadStatus.processing,
  };
}
