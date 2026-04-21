import 'package:meshica_mobile_app/domain/model/profile.dart';
import 'package:meshica_mobile_app/domain/usecase/providers.dart';
import 'package:meshica_mobile_app/presentation/pages/profile_edit/state/profile_edit_page_state.dart';
import 'package:meshica_mobile_app/presentation/shared/error_message/resolve_error_message.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'profile_edit_page_controller.g.dart';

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
    if (currentState == null || currentState.isSubmitting) {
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
}
