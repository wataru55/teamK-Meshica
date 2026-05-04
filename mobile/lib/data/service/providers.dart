import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:meshica_mobile_app/data/service/auth_access_token_resolver.dart';
import 'package:meshica_mobile_app/data/service/auth_browser_service.dart';
import 'package:meshica_mobile_app/data/service/auth_browser_service_flutter_web_auth.dart';
import 'package:meshica_mobile_app/data/service/auth_token_service.dart';
import 'package:meshica_mobile_app/data/service/auth_token_service_oauth2.dart';
import 'package:meshica_mobile_app/data/service/chat_api_service.dart';
import 'package:meshica_mobile_app/data/service/chat_api_service_connect.dart';
import 'package:meshica_mobile_app/data/service/connect/connect_providers.dart';
import 'package:meshica_mobile_app/data/service/connect/generated/public/auth/v1/identity.connect.client.dart';
import 'package:meshica_mobile_app/data/service/connect/generated/public/community/v1/user.connect.client.dart';
import 'package:meshica_mobile_app/data/service/connect/generated/public/interaction/v1/destination-recommendation.connect.client.dart';
import 'package:meshica_mobile_app/data/service/connect/generated/public/interaction/v1/interaction.connect.client.dart';
import 'package:meshica_mobile_app/data/service/connect/generated/public/interaction/v1/topic-recommendation.connect.client.dart';
import 'package:meshica_mobile_app/data/service/connect/generated/public/matchmaking/v1/matchmaking.connect.client.dart';
import 'package:meshica_mobile_app/data/service/destination_recommendation_api_service.dart';
import 'package:meshica_mobile_app/data/service/destination_recommendation_api_service_connect.dart';
import 'package:meshica_mobile_app/data/service/device_location_service.dart';
import 'package:meshica_mobile_app/data/service/device_location_service_geolocator.dart';
import 'package:meshica_mobile_app/data/service/history_api_service.dart';
import 'package:meshica_mobile_app/data/service/history_api_service_connect.dart';
import 'package:meshica_mobile_app/data/service/identity_api_service.dart';
import 'package:meshica_mobile_app/data/service/identity_api_service_connect.dart';
import 'package:meshica_mobile_app/data/service/image_picker_service.dart';
import 'package:meshica_mobile_app/data/service/image_picker_service_image_picker.dart';
import 'package:meshica_mobile_app/data/service/image_processing_service.dart';
import 'package:meshica_mobile_app/data/service/image_processing_service_flutter.dart';
import 'package:meshica_mobile_app/data/service/image_upload_service.dart';
import 'package:meshica_mobile_app/data/service/image_upload_service_dio.dart';
import 'package:meshica_mobile_app/data/service/local_storage/auth_session_store.dart';
import 'package:meshica_mobile_app/data/service/matchmaking_api_service.dart';
import 'package:meshica_mobile_app/data/service/matchmaking_api_service_connect.dart';
import 'package:meshica_mobile_app/data/service/matchmaking_session_api_service.dart';
import 'package:meshica_mobile_app/data/service/matchmaking_session_api_service_connect.dart';
import 'package:meshica_mobile_app/data/service/overall_matching_status_api_service.dart';
import 'package:meshica_mobile_app/data/service/overall_matching_status_api_service_connect.dart';
import 'package:meshica_mobile_app/data/service/party_participants_api_service.dart';
import 'package:meshica_mobile_app/data/service/party_participants_api_service_connect.dart';
import 'package:meshica_mobile_app/data/service/profile_api_service.dart';
import 'package:meshica_mobile_app/data/service/profile_api_service_connect.dart';
import 'package:meshica_mobile_app/data/service/topic_recommendation_api_service.dart';
import 'package:meshica_mobile_app/data/service/topic_recommendation_api_service_connect.dart';

export 'auth_access_token_resolver.dart';
export 'auth_browser_service.dart';
export 'auth_browser_service_flutter_web_auth.dart';
export 'auth_token_service.dart';
export 'auth_token_service_oauth2.dart';
export 'chat_api_service.dart';
export 'chat_api_service_connect.dart';
export 'connect/connect_providers.dart';
export 'destination_recommendation_api_service.dart';
export 'destination_recommendation_api_service_connect.dart';
export 'device_location_service.dart';
export 'device_location_service_geolocator.dart';
export 'history_api_service.dart';
export 'history_api_service_connect.dart';
export 'identity_api_service.dart';
export 'identity_api_service_connect.dart';
export 'image_picker_service.dart';
export 'image_picker_service_image_picker.dart';
export 'image_processing_service.dart';
export 'image_processing_service_flutter.dart';
export 'image_upload_service.dart';
export 'image_upload_service_dio.dart';
export 'local_storage/auth_session_store.dart';
export 'local_storage/flutter_secure_storage_adapter.dart';
export 'local_storage/preferences_data_source.dart';
export 'local_storage/secure_storage_install_guard.dart';
export 'local_storage/shared_preferences_storage.dart';
export 'matchmaking_api_service.dart';
export 'matchmaking_api_service_connect.dart';
export 'matchmaking_session_api_service.dart';
export 'matchmaking_session_api_service_connect.dart';
export 'overall_matching_status_api_service.dart';
export 'overall_matching_status_api_service_connect.dart';
export 'party_participants_api_service.dart';
export 'party_participants_api_service_connect.dart';
export 'profile_api_service.dart';
export 'profile_api_service_connect.dart';
export 'topic_recommendation_api_service.dart';
export 'topic_recommendation_api_service_connect.dart';

/// チャット API service の実装を返します。
///
/// unary RPC と server streaming RPC で HTTP/2 connection を共有しないよう、
/// それぞれ専用の transport から `InteractionServiceClient` を作ります。
final chatApiServiceProvider = Provider<ChatApiService>((ref) {
  final unaryTransport = ref.watch(connectUnaryTransportProvider);
  final streamingTransport = ref.watch(connectStreamingTransportProvider);

  return ConnectChatApiService(
    unaryClient: InteractionServiceClient(unaryTransport),
    streamingClient: InteractionServiceClient(streamingTransport),
  );
});

/// 目的地レコメンド API service の実装を返します。
///
/// server streaming RPC のため、streaming 専用 transport を使います。
final destinationRecommendationApiServiceProvider =
    Provider<DestinationRecommendationApiService>((ref) {
      final transport = ref.watch(connectStreamingTransportProvider);
      return ConnectDestinationRecommendationApiService(
        DestinationRecommendationServiceClient(transport),
      );
    });

/// 話題レコメンド API service の実装を返します。
///
/// server streaming RPC のため、streaming 専用 transport を使います。
final topicRecommendationApiServiceProvider =
    Provider<TopicRecommendationApiService>((ref) {
      final transport = ref.watch(connectStreamingTransportProvider);
      return ConnectTopicRecommendationApiService(
        TopicRecommendationServiceClient(transport),
      );
    });

/// 認証 API service の実装を返します（Unary transport を使います）。
final identityApiServiceProvider = Provider<IdentityApiService>((ref) {
  final transport = ref.watch(connectUnaryTransportProvider);
  return ConnectIdentityApiService(IdentityServiceClient(transport));
});

/// S3 直接画像 upload service の実装を返します。
final imageUploadServiceProvider = Provider<ImageUploadService>((_) {
  return DioImageUploadService();
});

/// OS 画像 picker service の実装を返します。
final imagePickerServiceProvider = Provider<ImagePickerService>((_) {
  return ImagePickerPluginService();
});

/// 画像 crop / compress service の実装を返します。
final imageProcessingServiceProvider = Provider<ImageProcessingService>((_) {
  return FlutterImageProcessingService();
});

/// システムブラウザ認可 service の実装を返します。
final authBrowserServiceProvider = Provider<AuthBrowserService>((ref) {
  return const FlutterWebAuth2AuthBrowserService();
});

/// Cognito token service の実装を返します。
final authTokenServiceProvider = Provider<AuthTokenService>((ref) {
  return OAuth2AuthTokenService();
});

/// Connect transport から使う bearer token resolver を返します。
final authAccessTokenResolverProvider = Provider<AuthAccessTokenResolver>((
  ref,
) {
  final sessionStore = ref.watch(authSessionStoreProvider);
  final tokenService = ref.watch(authTokenServiceProvider);

  return AuthAccessTokenResolver(sessionStore, tokenService);
});

/// 端末現在地 service の実装を返します。
final deviceLocationServiceProvider = Provider<DeviceLocationService>((ref) {
  return const GeolocatorDeviceLocationService();
});

/// 履歴 API service の実装を返します（Unary transport を使います）。
final historyApiServiceProvider = Provider<HistoryApiService>((ref) {
  final transport = ref.watch(connectUnaryTransportProvider);
  return ConnectHistoryApiService(InteractionServiceClient(transport));
});

/// マッチメイキング / バディ API service の実装を返します。
///
/// unary RPC と server streaming RPC で HTTP/2 connection を共有しないよう、
/// それぞれ専用の transport から `MatchmakingServiceClient` を作ります。
final matchmakingApiServiceProvider = Provider<MatchmakingApiService>((ref) {
  final unaryTransport = ref.watch(connectUnaryTransportProvider);
  final streamingTransport = ref.watch(connectStreamingTransportProvider);

  return ConnectMatchmakingApiService(
    unaryClient: MatchmakingServiceClient(unaryTransport),
    streamingClient: MatchmakingServiceClient(streamingTransport),
  );
});

/// マッチメイキング待機セッション API service の実装を返します。
final matchmakingSessionApiServiceProvider =
    Provider<MatchmakingSessionApiService>((ref) {
      final transport = ref.watch(connectStreamingTransportProvider);
      return ConnectMatchmakingSessionApiService(
        MatchmakingServiceClient(transport),
      );
    });

/// サービス全体の集計値 API service の実装を返します。
///
/// server streaming RPC (`SubscribeWaitingUserCount`) を含むため、
/// Unary とは HTTP/2 connection を共有しない streaming 専用 transport を使う。
final overallMatchingStatusApiServiceProvider =
    Provider<OverallMatchingStatusApiService>((ref) {
      final transport = ref.watch(connectStreamingTransportProvider);
      return ConnectOverallMatchingStatusApiService(
        MatchmakingServiceClient(transport),
      );
    });

/// パーティ参加者 API service の実装を返します。
final partyParticipantsApiServiceProvider =
    Provider<PartyParticipantsApiService>((ref) {
      final transport = ref.watch(connectUnaryTransportProvider);
      return ConnectPartyParticipantsApiService(
        InteractionServiceClient(transport),
      );
    });

/// プロフィール API service の実装を返します（Unary transport を使います）。
final profileApiServiceProvider = Provider<ProfileApiService>((ref) {
  final transport = ref.watch(connectUnaryTransportProvider);
  return ConnectProfileApiService(UserServiceClient(transport));
});
