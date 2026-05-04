import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hooks_riverpod/misc.dart';
import 'package:meshica_mobile_app/core/config/app_config.dart';
import 'package:meshica_mobile_app/data/repository_impl/auth_repository_impl.dart';
import 'package:meshica_mobile_app/data/repository_impl/avatar_upload_repository_impl.dart';
import 'package:meshica_mobile_app/data/repository_impl/buddy_repository_impl.dart';
import 'package:meshica_mobile_app/data/repository_impl/chat_repository_impl.dart';
import 'package:meshica_mobile_app/data/repository_impl/destination_recommendation_repository_impl.dart';
import 'package:meshica_mobile_app/data/repository_impl/developer_settings_repository_impl.dart';
import 'package:meshica_mobile_app/data/repository_impl/device_location_repository_impl.dart';
import 'package:meshica_mobile_app/data/repository_impl/external_url_launcher_repository_impl.dart';
import 'package:meshica_mobile_app/data/repository_impl/history_repository_impl.dart';
import 'package:meshica_mobile_app/data/repository_impl/image_upload_repository_impl.dart';
import 'package:meshica_mobile_app/data/repository_impl/local_image_picker_repository_impl.dart';
import 'package:meshica_mobile_app/data/repository_impl/matchmaking_repository_impl.dart';
import 'package:meshica_mobile_app/data/repository_impl/matchmaking_session_repository_impl.dart';
import 'package:meshica_mobile_app/data/repository_impl/overall_matching_status_repository_impl.dart';
import 'package:meshica_mobile_app/data/repository_impl/profile_repository_impl.dart';
import 'package:meshica_mobile_app/data/repository_impl/topic_recommendation_repository_impl.dart';
import 'package:meshica_mobile_app/data/repository_impl/user_activity_status_repository_impl.dart';
import 'package:meshica_mobile_app/data/service/providers.dart';
import 'package:meshica_mobile_app/domain/repository_interface/providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 本番起動時の依存実装を Provider override として組み立てます。
Future<List<Override>> createProdOverrides() async {
  final sharedPreferences = await SharedPreferences.getInstance();
  final preferencesStorage = SharedPreferencesStorage(sharedPreferences);
  final secureStorage = FlutterSecureStorageAdapter(
    const FlutterSecureStorage(),
  );

  await SecureStorageInstallGuard(
    preferencesStorage: preferencesStorage,
    secureStorage: secureStorage,
  ).ensureInitialized();

  return [
    sharedPreferencesProvider.overrideWithValue(sharedPreferences),
    chatRepositoryProvider.overrideWith((ref) {
      final apiService = ref.watch(chatApiServiceProvider);

      return ChatRepositoryImpl(apiService);
    }),
    destinationRecommendationRepositoryProvider.overrideWith((ref) {
      final apiService = ref.watch(destinationRecommendationApiServiceProvider);

      return DestinationRecommendationRepositoryImpl(apiService);
    }),
    topicRecommendationRepositoryProvider.overrideWith((ref) {
      final apiService = ref.watch(topicRecommendationApiServiceProvider);

      return TopicRecommendationRepositoryImpl(apiService);
    }),
    connectAuthTokenResolverProvider.overrideWith((ref) {
      final resolver = ref.watch(authAccessTokenResolverProvider);

      return resolver.resolveAccessToken;
    }),
    authRepositoryProvider.overrideWith((ref) {
      final identityApiService = ref.watch(identityApiServiceProvider);
      final tokenService = ref.watch(authTokenServiceProvider);
      final browserService = ref.watch(authBrowserServiceProvider);
      final sessionStore = ref.watch(authSessionStoreProvider);
      final secureStorageResetter = ref.watch(
        secureStorageInstallGuardProvider,
      );
      final accessTokenResolver = ref.watch(authAccessTokenResolverProvider);

      return AuthRepositoryImpl(
        identityApiService: identityApiService,
        tokenService: tokenService,
        browserService: browserService,
        sessionStore: sessionStore,
        secureStorageResetter: secureStorageResetter,
        accessTokenResolver: accessTokenResolver,
        redirectUri: Uri.parse(AppConfig.authRedirectUri),
      );
    }),
    developerSettingsRepositoryProvider.overrideWith((ref) {
      final preferencesDataSource = ref.watch(preferencesDataSourceProvider);
      final secureStorage = ref.watch(secureStorageProvider);

      return DeveloperSettingsRepositoryImpl(
        preferencesDataSource: preferencesDataSource,
        secureStorage: secureStorage,
      );
    }),
    deviceLocationRepositoryProvider.overrideWith((ref) {
      final service = ref.watch(deviceLocationServiceProvider);

      return DeviceLocationRepositoryImpl(service);
    }),
    externalUrlLauncherRepositoryProvider.overrideWith((ref) {
      return ExternalUrlLauncherRepositoryImpl();
    }),
    buddyRepositoryProvider.overrideWith((ref) {
      final apiService = ref.watch(matchmakingApiServiceProvider);

      return BuddyRepositoryImpl(apiService);
    }),
    localImagePickerRepositoryProvider.overrideWith((ref) {
      final pickerService = ref.watch(imagePickerServiceProvider);
      final processingService = ref.watch(imageProcessingServiceProvider);

      return LocalImagePickerRepositoryImpl(pickerService, processingService);
    }),
    imageUploadRepositoryProvider.overrideWith((ref) {
      final service = ref.watch(imageUploadServiceProvider);

      return ImageUploadRepositoryImpl(service);
    }),
    avatarUploadRepositoryProvider.overrideWith((ref) {
      final apiService = ref.watch(profileApiServiceProvider);

      return AvatarUploadRepositoryImpl(apiService);
    }),
    historyRepositoryProvider.overrideWith((ref) {
      final apiService = ref.watch(historyApiServiceProvider);

      return HistoryRepositoryImpl(apiService);
    }),
    matchmakingSessionRepositoryProvider.overrideWith((ref) {
      final matchmakingSessionApiService = ref.watch(
        matchmakingSessionApiServiceProvider,
      );
      final partyParticipantsApiService = ref.watch(
        partyParticipantsApiServiceProvider,
      );

      return MatchmakingSessionRepositoryImpl(
        matchmakingSessionApiService,
        partyParticipantsApiService,
      );
    }),

    matchmakingRepositoryProvider.overrideWith((ref) {
      final apiService = ref.watch(matchmakingApiServiceProvider);

      return MatchmakingRepositoryImpl(apiService);
    }),
    userActivityStatusRepositoryProvider.overrideWith((ref) {
      final apiService = ref.watch(matchmakingApiServiceProvider);

      return UserActivityStatusRepositoryImpl(apiService);
    }),
    overallMatchingStatusRepositoryProvider.overrideWith((ref) {
      final apiService = ref.watch(overallMatchingStatusApiServiceProvider);

      return OverallMatchingStatusRepositoryImpl(apiService);
    }),
    profileRepositoryProvider.overrideWith((ref) {
      final apiService = ref.watch(profileApiServiceProvider);

      return ProfileRepositoryImpl(apiService);
    }),
  ];
}
