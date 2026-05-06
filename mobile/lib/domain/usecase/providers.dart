import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:meshica_mobile_app/domain/repository_interface/providers.dart';
import 'package:meshica_mobile_app/domain/usecase/cancel_matchmaking_use_case.dart';
import 'package:meshica_mobile_app/domain/usecase/check_device_location_permission_use_case.dart';
import 'package:meshica_mobile_app/domain/usecase/complete_login_use_case.dart';
import 'package:meshica_mobile_app/domain/usecase/create_buddy_by_invite_code_use_case.dart';
import 'package:meshica_mobile_app/domain/usecase/create_buddy_by_invite_code_with_current_location_use_case.dart';
import 'package:meshica_mobile_app/domain/usecase/create_my_invite_code_use_case.dart';
import 'package:meshica_mobile_app/domain/usecase/create_my_invite_code_with_current_location_use_case.dart';
import 'package:meshica_mobile_app/domain/usecase/delete_my_buddy_use_case.dart';
import 'package:meshica_mobile_app/domain/usecase/edit_local_image_use_case.dart';
import 'package:meshica_mobile_app/domain/usecase/ensure_valid_access_token_use_case.dart';
import 'package:meshica_mobile_app/domain/usecase/fetch_current_device_location_use_case.dart';
import 'package:meshica_mobile_app/domain/usecase/fetch_my_activity_status_use_case.dart';
import 'package:meshica_mobile_app/domain/usecase/fetch_overall_matching_status_use_case.dart';
import 'package:meshica_mobile_app/domain/usecase/get_matched_party_use_case.dart';
import 'package:meshica_mobile_app/domain/usecase/get_user_profile_use_case.dart';
import 'package:meshica_mobile_app/domain/usecase/list_history_summaries_use_case.dart';
import 'package:meshica_mobile_app/domain/usecase/list_party_messages_use_case.dart';
import 'package:meshica_mobile_app/domain/usecase/load_chat_use_case.dart';
import 'package:meshica_mobile_app/domain/usecase/load_developer_storage_snapshot_use_case.dart';
import 'package:meshica_mobile_app/domain/usecase/logout_use_case.dart';
import 'package:meshica_mobile_app/domain/usecase/open_external_url_use_case.dart';
import 'package:meshica_mobile_app/domain/usecase/pick_local_image_use_case.dart';
import 'package:meshica_mobile_app/domain/usecase/refresh_access_token_use_case.dart';
import 'package:meshica_mobile_app/domain/usecase/request_destination_recommendation_use_case.dart';
import 'package:meshica_mobile_app/domain/usecase/request_device_location_permission_use_case.dart';
import 'package:meshica_mobile_app/domain/usecase/request_login_authorization_use_case.dart';
import 'package:meshica_mobile_app/domain/usecase/request_logout_authorization_use_case.dart';
import 'package:meshica_mobile_app/domain/usecase/request_topic_recommendation_use_case.dart';
import 'package:meshica_mobile_app/domain/usecase/restore_login_session_use_case.dart';
import 'package:meshica_mobile_app/domain/usecase/send_party_message_use_case.dart';
import 'package:meshica_mobile_app/domain/usecase/set_developer_dummy_toggle_use_case.dart';
import 'package:meshica_mobile_app/domain/usecase/start_login_use_case.dart';
import 'package:meshica_mobile_app/domain/usecase/start_matchmaking_use_case.dart';
import 'package:meshica_mobile_app/domain/usecase/update_my_profile_use_case.dart';
import 'package:meshica_mobile_app/domain/usecase/upload_image_with_presigned_post_use_case.dart';
import 'package:meshica_mobile_app/domain/usecase/upload_my_avatar_use_case.dart';
import 'package:meshica_mobile_app/domain/usecase/watch_my_activity_status_use_case.dart';
import 'package:meshica_mobile_app/domain/usecase/watch_my_buddy_use_case.dart';
import 'package:meshica_mobile_app/domain/usecase/watch_my_message_events_use_case.dart';

/// ログイン開始 use case の provider です。
final startLoginUseCaseProvider = Provider<StartLoginUseCase>((ref) {
  final repository = ref.watch(authRepositoryProvider);

  return StartLoginUseCase(repository);
});

/// システムブラウザ認可 use case の provider です。
final requestLoginAuthorizationUseCaseProvider =
    Provider<RequestLoginAuthorizationUseCase>((ref) {
      final repository = ref.watch(authRepositoryProvider);

      return RequestLoginAuthorizationUseCase(repository);
    });

/// システムブラウザ logout use case の provider です。
final requestLogoutAuthorizationUseCaseProvider =
    Provider<RequestLogoutAuthorizationUseCase>((ref) {
      final repository = ref.watch(authRepositoryProvider);

      return RequestLogoutAuthorizationUseCase(repository);
    });

/// ログイン完了 use case の provider です。
final completeLoginUseCaseProvider = Provider<CompleteLoginUseCase>((ref) {
  final repository = ref.watch(authRepositoryProvider);

  return CompleteLoginUseCase(repository);
});

/// 保存済み session 復元 use case の provider です。
final restoreLoginSessionUseCaseProvider = Provider<RestoreLoginSessionUseCase>(
  (ref) {
    final repository = ref.watch(authRepositoryProvider);

    return RestoreLoginSessionUseCase(repository);
  },
);

/// Access Token 解決 use case の provider です。
final ensureValidAccessTokenUseCaseProvider =
    Provider<EnsureValidAccessTokenUseCase>((ref) {
      final repository = ref.watch(authRepositoryProvider);

      return EnsureValidAccessTokenUseCase(repository);
    });

/// Access Token 更新 use case の provider です。
final refreshAccessTokenUseCaseProvider = Provider<RefreshAccessTokenUseCase>((
  ref,
) {
  final repository = ref.watch(authRepositoryProvider);

  return RefreshAccessTokenUseCase(repository);
});

/// ログアウト use case の provider です。
final logoutUseCaseProvider = Provider<LogoutUseCase>((ref) {
  final repository = ref.watch(authRepositoryProvider);

  return LogoutUseCase(repository);
});

/// 開発者画面 storage snapshot 取得 use case の provider です。
final loadDeveloperStorageSnapshotUseCaseProvider =
    Provider<LoadDeveloperStorageSnapshotUseCase>((ref) {
      final repository = ref.watch(developerSettingsRepositoryProvider);

      return LoadDeveloperStorageSnapshotUseCase(repository);
    });

/// 開発者画面 dummy toggle 保存 use case の provider です。
final setDeveloperDummyToggleUseCaseProvider =
    Provider<SetDeveloperDummyToggleUseCase>((ref) {
      final repository = ref.watch(developerSettingsRepositoryProvider);

      return SetDeveloperDummyToggleUseCase(repository);
    });

/// 外部 URL 起動 use case の provider です。
final openExternalUrlUseCaseProvider = Provider<OpenExternalUrlUseCase>((ref) {
  final repository = ref.watch(externalUrlLauncherRepositoryProvider);

  return OpenExternalUrlUseCase(repository);
});

/// 端末画像 picker 起動 use case の provider です。
final pickLocalImageUseCaseProvider = Provider<PickLocalImageUseCase>((ref) {
  final repository = ref.watch(localImagePickerRepositoryProvider);

  return PickLocalImageUseCase(repository);
});

/// 端末画像編集 use case の provider です。
final editLocalImageUseCaseProvider = Provider<EditLocalImageUseCase>((ref) {
  final repository = ref.watch(localImagePickerRepositoryProvider);

  return EditLocalImageUseCase(repository);
});

/// S3 直接画像 upload use case の provider です。
final uploadImageWithPresignedPostUseCaseProvider =
    Provider<UploadImageWithPresignedPostUseCase>((ref) {
      final repository = ref.watch(imageUploadRepositoryProvider);

      return UploadImageWithPresignedPostUseCase(repository);
    });

/// プロフィール avatar upload use case の provider です。
final uploadMyAvatarUseCaseProvider = Provider<UploadMyAvatarUseCase>((ref) {
  final avatarUploadRepository = ref.watch(avatarUploadRepositoryProvider);
  final uploadImageUseCase = ref.watch(
    uploadImageWithPresignedPostUseCaseProvider,
  );

  return UploadMyAvatarUseCase(
    avatarUploadRepository: avatarUploadRepository,
    uploadImageUseCase: uploadImageUseCase,
  );
});

/// 履歴一覧取得 use case の provider です。
final listHistorySummariesUseCaseProvider =
    Provider<ListHistorySummariesUseCase>((ref) {
      final repository = ref.watch(historyRepositoryProvider);

      return ListHistorySummariesUseCase(repository);
    });

/// マッチメイキング開始 use case の provider です。
final startMatchmakingUseCaseProvider = Provider<StartMatchmakingUseCase>((
  ref,
) {
  final repository = ref.watch(matchmakingSessionRepositoryProvider);

  return StartMatchmakingUseCase(repository);
});

/// マッチメイキングキャンセル use case の provider です。
final cancelMatchmakingUseCaseProvider = Provider<CancelMatchmakingUseCase>((
  ref,
) {
  final repository = ref.watch(matchmakingSessionRepositoryProvider);

  return CancelMatchmakingUseCase(repository);
});

/// マッチ成立済みパーティ取得 use case の provider です。
final getMatchedPartyUseCaseProvider = Provider<GetMatchedPartyUseCase>((ref) {
  final repository = ref.watch(matchmakingSessionRepositoryProvider);

  return GetMatchedPartyUseCase(repository);
});

/// ログイン中ユーザー活動状態取得 use case の provider です。
final fetchMyActivityStatusUseCaseProvider =
    Provider<FetchMyActivityStatusUseCase>((ref) {
      final repository = ref.watch(userActivityStatusRepositoryProvider);

      return FetchMyActivityStatusUseCase(repository);
    });

/// ログイン中ユーザー活動状態購読 use case の provider です。
final watchMyActivityStatusUseCaseProvider =
    Provider<WatchMyActivityStatusUseCase>((ref) {
      final repository = ref.watch(userActivityStatusRepositoryProvider);

      return WatchMyActivityStatusUseCase(repository);
    });

/// ログイン中ユーザーのバディ状態購読 use case の provider です。
final watchMyBuddyUseCaseProvider = Provider<WatchMyBuddyUseCase>((ref) {
  final repository = ref.watch(userActivityStatusRepositoryProvider);

  return WatchMyBuddyUseCase(repository);
});

/// バディ招待コード発行 use case の provider です。
final createMyInviteCodeUseCaseProvider = Provider<CreateMyInviteCodeUseCase>((
  ref,
) {
  final repository = ref.watch(buddyRepositoryProvider);

  return CreateMyInviteCodeUseCase(repository);
});

/// 招待コードによるバディ作成 use case の provider です。
final createBuddyByInviteCodeUseCaseProvider =
    Provider<CreateBuddyByInviteCodeUseCase>((ref) {
      final repository = ref.watch(buddyRepositoryProvider);

      return CreateBuddyByInviteCodeUseCase(repository);
    });

/// 現在地取得つきバディ招待コード発行 use case の provider です。
final createMyInviteCodeWithCurrentLocationUseCaseProvider =
    Provider<CreateMyInviteCodeWithCurrentLocationUseCase>((ref) {
      final buddyRepository = ref.watch(buddyRepositoryProvider);
      final deviceLocationRepository = ref.watch(
        deviceLocationRepositoryProvider,
      );

      return CreateMyInviteCodeWithCurrentLocationUseCase(
        buddyRepository,
        deviceLocationRepository,
      );
    });

/// 現在地取得つき招待コードによるバディ作成 use case の provider です。
final createBuddyByInviteCodeWithCurrentLocationUseCaseProvider =
    Provider<CreateBuddyByInviteCodeWithCurrentLocationUseCase>((ref) {
      final buddyRepository = ref.watch(buddyRepositoryProvider);
      final deviceLocationRepository = ref.watch(
        deviceLocationRepositoryProvider,
      );

      return CreateBuddyByInviteCodeWithCurrentLocationUseCase(
        buddyRepository,
        deviceLocationRepository,
      );
    });

/// バディ解除 use case の provider です。
final deleteMyBuddyUseCaseProvider = Provider<DeleteMyBuddyUseCase>((ref) {
  final repository = ref.watch(buddyRepositoryProvider);

  return DeleteMyBuddyUseCase(repository);
});

/// 端末位置情報 permission 確認 use case の provider です。
final checkDeviceLocationPermissionUseCaseProvider =
    Provider<CheckDeviceLocationPermissionUseCase>((ref) {
      final repository = ref.watch(deviceLocationRepositoryProvider);

      return CheckDeviceLocationPermissionUseCase(repository);
    });

/// 端末位置情報 permission リクエスト use case の provider です。
final requestDeviceLocationPermissionUseCaseProvider =
    Provider<RequestDeviceLocationPermissionUseCase>((ref) {
      final repository = ref.watch(deviceLocationRepositoryProvider);

      return RequestDeviceLocationPermissionUseCase(repository);
    });

/// 端末現在地取得 use case の provider です。
final fetchCurrentDeviceLocationUseCaseProvider =
    Provider<FetchCurrentDeviceLocationUseCase>((ref) {
      final repository = ref.watch(deviceLocationRepositoryProvider);

      return FetchCurrentDeviceLocationUseCase(repository);
    });

/// サービス全体集計値取得 use case の provider です。
final fetchOverallMatchingStatusUseCaseProvider =
    Provider<FetchOverallMatchingStatusUseCase>((ref) {
      final repository = ref.watch(overallMatchingStatusRepositoryProvider);

      return FetchOverallMatchingStatusUseCase(repository);
    });

/// プロフィール取得 use case の provider です。
final getUserProfileUseCaseProvider = Provider<GetUserProfileUseCase>((ref) {
  final repository = ref.watch(profileRepositoryProvider);

  return GetUserProfileUseCase(repository);
});

/// プロフィール更新 use case の provider です。
final updateMyProfileUseCaseProvider = Provider<UpdateMyProfileUseCase>((ref) {
  final repository = ref.watch(profileRepositoryProvider);

  return UpdateMyProfileUseCase(repository);
});

/// チャット初期表示データ取得 use case の provider です。
final loadChatUseCaseProvider = Provider<LoadChatUseCase>((ref) {
  final repository = ref.watch(chatRepositoryProvider);

  return LoadChatUseCase(repository);
});

/// チャット会話履歴取得 use case の provider です。
final listPartyMessagesUseCaseProvider = Provider<ListPartyMessagesUseCase>((
  ref,
) {
  final repository = ref.watch(chatRepositoryProvider);

  return ListPartyMessagesUseCase(repository);
});

/// チャット送信 use case の provider です。
final sendPartyMessageUseCaseProvider = Provider<SendPartyMessageUseCase>((
  ref,
) {
  final repository = ref.watch(chatRepositoryProvider);

  return SendPartyMessageUseCase(repository);
});

/// 新着メッセージ購読 use case の provider です。
final watchMyMessageEventsUseCaseProvider =
    Provider<WatchMyMessageEventsUseCase>((ref) {
      final repository = ref.watch(chatRepositoryProvider);

      return WatchMyMessageEventsUseCase(repository);
    });

/// 目的地レコメンド要求 use case の provider です。
final requestDestinationRecommendationUseCaseProvider =
    Provider<RequestDestinationRecommendationUseCase>((ref) {
      final repository = ref.watch(destinationRecommendationRepositoryProvider);

      return RequestDestinationRecommendationUseCase(repository);
    });

/// 話題レコメンド要求 use case の provider です。
final requestTopicRecommendationUseCaseProvider =
    Provider<RequestTopicRecommendationUseCase>((ref) {
      final repository = ref.watch(topicRecommendationRepositoryProvider);

      return RequestTopicRecommendationUseCase(repository);
    });
