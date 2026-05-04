import 'package:hooks_riverpod/misc.dart';
import 'package:meshica_mobile_app/core/config/mock_app_data.dart';
import 'package:meshica_mobile_app/data/repository_impl/developer_settings_repository_impl.dart';
import 'package:meshica_mobile_app/data/repository_impl/external_url_launcher_repository_impl.dart';
import 'package:meshica_mobile_app/data/repository_impl/fake/mock_auth_repository.dart';
import 'package:meshica_mobile_app/data/repository_impl/fake/mock_avatar_upload_repository.dart';
import 'package:meshica_mobile_app/data/repository_impl/fake/mock_buddy_repository.dart';
import 'package:meshica_mobile_app/data/repository_impl/fake/mock_chat_repository.dart';
import 'package:meshica_mobile_app/data/repository_impl/fake/mock_destination_recommendation_repository.dart';
import 'package:meshica_mobile_app/data/repository_impl/fake/mock_device_location_repository.dart';
import 'package:meshica_mobile_app/data/repository_impl/fake/mock_history_repository.dart';
import 'package:meshica_mobile_app/data/repository_impl/fake/mock_image_upload_repository.dart';
import 'package:meshica_mobile_app/data/repository_impl/fake/mock_matchmaking_repository.dart';
import 'package:meshica_mobile_app/data/repository_impl/fake/mock_matchmaking_session_repository.dart';
import 'package:meshica_mobile_app/data/repository_impl/fake/mock_overall_matching_status_repository.dart';
import 'package:meshica_mobile_app/data/repository_impl/fake/mock_profile_repository.dart';
import 'package:meshica_mobile_app/data/repository_impl/fake/mock_topic_recommendation_repository.dart';
import 'package:meshica_mobile_app/data/repository_impl/fake/mock_user_activity_status_repository.dart';
import 'package:meshica_mobile_app/data/repository_impl/local_image_picker_repository_impl.dart';
import 'package:meshica_mobile_app/data/service/connect/generated/google/protobuf/timestamp.pb.dart'
    as google_pb;
import 'package:meshica_mobile_app/data/service/connect/generated/public/matchmaking/v1/matchmaking.pb.dart';
import 'package:meshica_mobile_app/data/service/providers.dart';
import 'package:meshica_mobile_app/domain/repository_interface/providers.dart';
import 'package:meshica_mobile_app/presentation/shared/login_account_info/current_user_avatar_url_provider.dart';
import 'package:meshica_mobile_app/presentation/shared/login_account_info/current_user_id_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _mockCountedAt = google_pb.Timestamp.fromDateTime(
  DateTime.utc(2026, 4, 23),
);

/// モック起動時の依存実装を Provider override として組み立てます。
Future<List<Override>> createMockOverrides() async {
  final sharedPreferences = await SharedPreferences.getInstance();
  final chatRepository = MockChatRepository();
  final destinationRecommendationRepository =
      MockDestinationRecommendationRepository(chatRepository: chatRepository);
  final topicRecommendationRepository = MockTopicRecommendationRepository(
    chatRepository: chatRepository,
  );
  final historyRepository = MockHistoryRepository();
  final matchmakingSessionRepository = MockMatchmakingSessionRepository();
  final profileRepository = MockProfileRepository();
  final authRepository = MockAuthRepository();
  final deviceLocationRepository = MockDeviceLocationRepository();
  final buddyRepository = MockBuddyRepository();
  final imageUploadRepository = MockImageUploadRepository();
  const avatarUploadRepository = MockAvatarUploadRepository();
  final matchmakingRepository = MockMatchmakingRepository();
  final userActivityStatusRepository = MockUserActivityStatusRepository();
  final overallMatchingStatusRepository = MockOverallMatchingStatusRepository();

  return [
    sharedPreferencesProvider.overrideWithValue(sharedPreferences),
    connectAuthTokenResolverProvider.overrideWithValue(
      authRepository.ensureValidAccessToken,
    ),
    currentUserIdProvider.overrideWithValue(MockAppData.currentUserId),
    currentUserAvatarUrlProvider.overrideWithValue(
      MockAppData.currentUserAvatarUrl,
    ),
    chatRepositoryProvider.overrideWithValue(chatRepository),
    destinationRecommendationRepositoryProvider.overrideWithValue(
      destinationRecommendationRepository,
    ),
    topicRecommendationRepositoryProvider.overrideWithValue(
      topicRecommendationRepository,
    ),
    historyRepositoryProvider.overrideWithValue(historyRepository),
    authRepositoryProvider.overrideWithValue(authRepository),
    developerSettingsRepositoryProvider.overrideWith((ref) {
      final preferencesDataSource = ref.watch(preferencesDataSourceProvider);
      final secureStorage = ref.watch(secureStorageProvider);

      return DeveloperSettingsRepositoryImpl(
        preferencesDataSource: preferencesDataSource,
        secureStorage: secureStorage,
      );
    }),
    deviceLocationRepositoryProvider.overrideWithValue(
      deviceLocationRepository,
    ),
    externalUrlLauncherRepositoryProvider.overrideWith((ref) {
      return ExternalUrlLauncherRepositoryImpl();
    }),
    buddyRepositoryProvider.overrideWithValue(buddyRepository),
    localImagePickerRepositoryProvider.overrideWith((ref) {
      final pickerService = ref.watch(imagePickerServiceProvider);
      final processingService = ref.watch(imageProcessingServiceProvider);

      return LocalImagePickerRepositoryImpl(pickerService, processingService);
    }),
    imageUploadRepositoryProvider.overrideWithValue(imageUploadRepository),
    avatarUploadRepositoryProvider.overrideWithValue(avatarUploadRepository),
    matchmakingSessionRepositoryProvider.overrideWithValue(
      matchmakingSessionRepository,
    ),
    matchmakingRepositoryProvider.overrideWithValue(matchmakingRepository),
    userActivityStatusRepositoryProvider.overrideWithValue(
      userActivityStatusRepository,
    ),
    overallMatchingStatusRepositoryProvider.overrideWithValue(
      overallMatchingStatusRepository,
    ),
    overallMatchingStatusApiServiceProvider.overrideWithValue(
      const _MockOverallMatchingStatusApiService(),
    ),
    profileRepositoryProvider.overrideWithValue(profileRepository),
  ];
}

final class _MockOverallMatchingStatusApiService
    implements OverallMatchingStatusApiService {
  const _MockOverallMatchingStatusApiService();

  @override
  Stream<SubscribeWaitingUserCountResponse> subscribeWaitingUserCount(
    SubscribeWaitingUserCountRequest request,
  ) {
    return Stream.value(
      SubscribeWaitingUserCountResponse(
        waitingUserCount: 248,
        countedAt: _mockCountedAt,
      ),
    );
  }
}
