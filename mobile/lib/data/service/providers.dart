import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:meshica_mobile_app/data/service/connect/connect_providers.dart';
import 'package:meshica_mobile_app/data/service/connect/generated/public/community/v1/user.connect.client.dart';
import 'package:meshica_mobile_app/data/service/connect/generated/public/interaction/v1/interaction.connect.client.dart';
import 'package:meshica_mobile_app/data/service/connect/generated/public/matchmaking/v1/matchmaking.connect.client.dart';
import 'package:meshica_mobile_app/data/service/history_api_service.dart';
import 'package:meshica_mobile_app/data/service/history_api_service_connect.dart';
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

export 'connect/connect_providers.dart';
export 'history_api_service.dart';
export 'history_api_service_connect.dart';
export 'local_storage/flutter_secure_storage_adapter.dart';
export 'local_storage/preferences_data_source.dart';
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

/// 履歴 API service の実装を返します（Unary transport を使います）。
final historyApiServiceProvider = Provider<HistoryApiService>((ref) {
  final transport = ref.watch(connectUnaryTransportProvider);
  return ConnectHistoryApiService(InteractionServiceClient(transport));
});

/// マッチメイキング状態 API service の実装を返します（Unary transport を使います）。
final matchmakingApiServiceProvider = Provider<MatchmakingApiService>((ref) {
  final transport = ref.watch(connectUnaryTransportProvider);
  return ConnectMatchmakingApiService(MatchmakingServiceClient(transport));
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
    Provider<PartyParticipantsApiService>(
      (ref) {
        final transport = ref.watch(connectUnaryTransportProvider);
        return ConnectPartyParticipantsApiService(
          InteractionServiceClient(transport),
        );
      },
    );

/// プロフィール API service の実装を返します（Unary transport を使います）。
final profileApiServiceProvider = Provider<ProfileApiService>((ref) {
  final transport = ref.watch(connectUnaryTransportProvider);
  return ConnectProfileApiService(UserServiceClient(transport));
});
