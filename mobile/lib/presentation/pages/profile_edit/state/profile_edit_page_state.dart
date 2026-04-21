import 'package:meshica_mobile_app/domain/model/profile.dart';

/// `ProfileEditPage` が描画に使う state です。
final class ProfileEditPageState {
  const ProfileEditPageState({
    required this.profile,
    this.isSubmitting = false,
    this.submissionErrorMessage,
  });

  final Profile profile;
  final bool isSubmitting;
  final String? submissionErrorMessage;

  ProfileEditPageState copyWith({
    Profile? profile,
    bool? isSubmitting,
    String? submissionErrorMessage,
    bool clearSubmissionErrorMessage = false,
  }) {
    return ProfileEditPageState(
      profile: profile ?? this.profile,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      submissionErrorMessage: clearSubmissionErrorMessage
          ? null
          : submissionErrorMessage ?? this.submissionErrorMessage,
    );
  }
}
