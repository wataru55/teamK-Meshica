import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:meshica_mobile_app/domain/model/matched_party.dart';

part 'matchmaking_page_state.freezed.dart';

/// `MatchmakingPage` が扱う表示フェーズです。
enum MatchmakingPhase {
  locationChecking,
  locationRequired,
  locationFailure,
  searching,
  resolvingMatch,
  matched,
  error,
}

/// `MatchmakingPage` の描画に必要な state をまとめた不変モデルです。
@freezed
abstract class MatchmakingPageState with _$MatchmakingPageState {
  const MatchmakingPageState._();

  const factory MatchmakingPageState({
    @Default(MatchmakingPhase.locationChecking) MatchmakingPhase phase,
    String? partyId,
    @Default(<MatchedPartyParticipant>[])
    List<MatchedPartyParticipant> participants,
    String? currentUserId,
    String? currentUserAvatarUrl,
    @Default(false) bool isCancelling,
    Object? error,
  }) = _MatchmakingPageState;

  /// ログイン中ユーザー情報だけを含む初期 state を返します。
  factory MatchmakingPageState.initial({
    required String? currentUserId,
    required String? currentUserAvatarUrl,
  }) {
    return MatchmakingPageState(
      currentUserId: currentUserId,
      currentUserAvatarUrl: currentUserAvatarUrl,
    );
  }
}
