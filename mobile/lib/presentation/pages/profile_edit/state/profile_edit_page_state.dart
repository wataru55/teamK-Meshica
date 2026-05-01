import 'package:meshica_mobile_app/domain/model/image_upload.dart';
import 'package:meshica_mobile_app/domain/model/profile.dart';

/// `ProfileEditPage` の avatar upload 状態です。
enum ProfileAvatarUploadStatus {
  /// 通常編集中です。
  editing,

  /// OS picker / camera を起動中です。
  picking,

  /// crop UI を起動中、または crop 操作中です。
  cropping,

  /// EXIF 削除、resize、quality 圧縮中です。
  processing,

  /// backend に presigned POST 条件を要求中です。
  preparing,

  /// S3 へ画像 binary を upload 中です。
  uploading,

  /// backend finalize を実行中です。
  finalizing,

  /// avatar 更新が完了しました。
  success,

  /// avatar 更新に失敗しました。
  failure,

  /// picker / crop がキャンセルされました。
  canceled,
}

extension ProfileAvatarUploadStatusEx on ProfileAvatarUploadStatus {
  /// avatar upload 中で、二重実行を止めるべき状態かどうかを返します。
  bool get isInProgress {
    return switch (this) {
      ProfileAvatarUploadStatus.picking ||
      ProfileAvatarUploadStatus.cropping ||
      ProfileAvatarUploadStatus.processing ||
      ProfileAvatarUploadStatus.preparing ||
      ProfileAvatarUploadStatus.uploading ||
      ProfileAvatarUploadStatus.finalizing => true,
      ProfileAvatarUploadStatus.editing ||
      ProfileAvatarUploadStatus.success ||
      ProfileAvatarUploadStatus.failure ||
      ProfileAvatarUploadStatus.canceled => false,
    };
  }
}

/// `ProfileEditPage` が描画に使う state です。
final class ProfileEditPageState {
  const ProfileEditPageState({
    required this.profile,
    this.isSubmitting = false,
    this.submissionErrorMessage,
    this.avatarUploadStatus = ProfileAvatarUploadStatus.editing,
    this.avatarUploadProgress,
    this.avatarUploadErrorMessage,
  });

  final Profile profile;
  final bool isSubmitting;
  final String? submissionErrorMessage;
  final ProfileAvatarUploadStatus avatarUploadStatus;
  final ImageUploadProgress? avatarUploadProgress;
  final String? avatarUploadErrorMessage;

  /// avatar upload の中間状態かどうかを返します。
  bool get isAvatarUploadInProgress => avatarUploadStatus.isInProgress;

  ProfileEditPageState copyWith({
    Profile? profile,
    bool? isSubmitting,
    String? submissionErrorMessage,
    bool clearSubmissionErrorMessage = false,
    ProfileAvatarUploadStatus? avatarUploadStatus,
    ImageUploadProgress? avatarUploadProgress,
    bool clearAvatarUploadProgress = false,
    String? avatarUploadErrorMessage,
    bool clearAvatarUploadErrorMessage = false,
  }) {
    return ProfileEditPageState(
      profile: profile ?? this.profile,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      submissionErrorMessage: clearSubmissionErrorMessage
          ? null
          : submissionErrorMessage ?? this.submissionErrorMessage,
      avatarUploadStatus: avatarUploadStatus ?? this.avatarUploadStatus,
      avatarUploadProgress: clearAvatarUploadProgress
          ? null
          : avatarUploadProgress ?? this.avatarUploadProgress,
      avatarUploadErrorMessage: clearAvatarUploadErrorMessage
          ? null
          : avatarUploadErrorMessage ?? this.avatarUploadErrorMessage,
    );
  }
}
