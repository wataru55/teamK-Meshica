import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:meshica_mobile_app/domain/repository_interface/providers.dart';
import 'package:meshica_mobile_app/domain/usecase/cancel_matchmaking_use_case.dart';
import 'package:meshica_mobile_app/domain/usecase/fetch_my_activity_status_use_case.dart';
import 'package:meshica_mobile_app/domain/usecase/fetch_overall_matching_status_use_case.dart';
import 'package:meshica_mobile_app/domain/usecase/get_matched_party_use_case.dart';
import 'package:meshica_mobile_app/domain/usecase/get_user_profile_use_case.dart';
import 'package:meshica_mobile_app/domain/usecase/list_history_summaries_use_case.dart';
import 'package:meshica_mobile_app/domain/usecase/start_matchmaking_use_case.dart';
import 'package:meshica_mobile_app/domain/usecase/update_my_profile_use_case.dart';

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
