import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:meshica_mobile_app/domain/model/matchmaking_status.dart';
import 'package:meshica_mobile_app/domain/model/overall_matching_status.dart';
import 'package:meshica_mobile_app/domain/model/user_activity_status.dart';

part 'home_page_state.freezed.dart';

/// `HomePage` の描画に必要な状態をまとめた page state です。
@freezed
abstract class HomePageState with _$HomePageState {
  const HomePageState._();

  /// 本人の活動状態と全体の待機人数集計を保持します。
  const factory HomePageState({
    required UserActivityStatus activityStatus,
    required OverallMatchingStatus overallStatus,

    /// 初回表示成功後に activity status stream の再接続中かどうかです。
    @Default(false) bool isActivityStatusReconnecting,

    /// 初回表示成功後に待機人数 stream の再接続中かどうかです。
    @Default(false) bool isWaitingCountReconnecting,
  }) = _HomePageState;

  /// 現在のマッチメイキング状態です。
  MatchmakingStatus get matchmakingStatus => activityStatus.matchmakingStatus;

  /// 現在の待機人数です。
  int get waitingUserCount => overallStatus.waitingUserCount;

  /// 待機画面へ自動遷移すべきかを返します。
  bool get shouldRedirectToMatchmaking =>
      matchmakingStatus == MatchmakingStatus.waiting;
}
