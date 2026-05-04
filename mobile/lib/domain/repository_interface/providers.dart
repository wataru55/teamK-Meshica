import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:meshica_mobile_app/domain/repository_interface/auth_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/avatar_upload_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/buddy_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/chat_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/destination_recommendation_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/developer_settings_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/device_location_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/external_url_launcher_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/history_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/image_upload_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/local_image_picker_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/matchmaking_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/matchmaking_session_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/overall_matching_status_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/profile_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/topic_recommendation_repository.dart';
import 'package:meshica_mobile_app/domain/repository_interface/user_activity_status_repository.dart';

/// チャット Repository 実装を注入するための provider です。
final chatRepositoryProvider = Provider<ChatRepository>(
  (_) => throw StateError('ChatRepository not initialized'),
);

/// 目的地レコメンド Repository 実装を注入するための provider です。
final destinationRecommendationRepositoryProvider =
    Provider<DestinationRecommendationRepository>(
      (_) => throw StateError(
        'DestinationRecommendationRepository not initialized',
      ),
    );

/// 話題レコメンド Repository 実装を注入するための provider です。
final topicRecommendationRepositoryProvider =
    Provider<TopicRecommendationRepository>(
      (_) => throw StateError('TopicRecommendationRepository not initialized'),
    );

/// 認証 Repository 実装を注入するための provider です。
final authRepositoryProvider = Provider<AuthRepository>(
  (_) => throw StateError('AuthRepository not initialized'),
);

/// 開発者画面 Repository 実装を注入するための provider です。
final developerSettingsRepositoryProvider =
    Provider<DeveloperSettingsRepository>(
      (_) => throw StateError('DeveloperSettingsRepository not initialized'),
    );

/// 端末現在地 Repository 実装を注入するための provider です。
final deviceLocationRepositoryProvider = Provider<DeviceLocationRepository>(
  (_) => throw StateError('DeviceLocationRepository not initialized'),
);

/// 外部 URL 起動 Repository 実装を注入するための provider です。
final externalUrlLauncherRepositoryProvider =
    Provider<ExternalUrlLauncherRepository>(
      (_) => throw StateError('ExternalUrlLauncherRepository not initialized'),
    );

/// バディ Repository 実装を注入するための provider です。
final buddyRepositoryProvider = Provider<BuddyRepository>(
  (_) => throw StateError('BuddyRepository not initialized'),
);

/// 画像 picker Repository 実装を注入するための provider です。
final localImagePickerRepositoryProvider = Provider<LocalImagePickerRepository>(
  (_) => throw StateError('LocalImagePickerRepository not initialized'),
);

/// S3 直接画像 upload Repository 実装を注入するための provider です。
final imageUploadRepositoryProvider = Provider<ImageUploadRepository>(
  (_) => throw StateError('ImageUploadRepository not initialized'),
);

/// プロフィール avatar upload Repository 実装を注入するための provider です。
final avatarUploadRepositoryProvider = Provider<AvatarUploadRepository>(
  (_) => throw StateError('AvatarUploadRepository not initialized'),
);

/// マッチメイキング Repository 実装を注入するための provider です。
final matchmakingRepositoryProvider = Provider<MatchmakingRepository>(
  (_) => throw StateError('MatchmakingRepository not initialized'),
);

/// ログイン中ユーザー活動状態 Repository 実装を注入するための provider です。
final userActivityStatusRepositoryProvider =
    Provider<UserActivityStatusRepository>(
      (_) => throw StateError('UserActivityStatusRepository not initialized'),
    );

/// サービス全体集計値 Repository 実装を注入するための provider です。
final overallMatchingStatusRepositoryProvider =
    Provider<OverallMatchingStatusRepository>(
      (_) =>
          throw StateError('OverallMatchingStatusRepository not initialized'),
    );

/// 履歴 Repository 実装を注入するための provider です。
final historyRepositoryProvider = Provider<HistoryRepository>(
  (_) => throw StateError('HistoryRepository not initialized'),
);

/// マッチメイキング画面用 Repository 実装を注入するための provider です。
final matchmakingSessionRepositoryProvider =
    Provider<MatchmakingSessionRepository>(
      (_) => throw StateError('MatchmakingSessionRepository not initialized'),
    );

/// プロフィール Repository 実装を注入するための provider です。
final profileRepositoryProvider = Provider<ProfileRepository>(
  (_) => throw StateError('ProfileRepository not initialized'),
);
