import 'package:meshica_mobile_app/domain/model/matched_party.dart';
import 'package:meshica_mobile_app/presentation/pages/matchmaking/state/matchmaking_page_state.dart';

const _maxSurroundingParticipantCount = 5;

/// `MatchmakingPage` の中央 + 周囲スロット向け配置結果です。
final class MatchmakingParticipantLayout {
  const MatchmakingParticipantLayout({
    required this.centerParticipant,
    required this.surroundingParticipants,
  });

  final MatchedPartyParticipant? centerParticipant;
  final List<MatchedPartyParticipant> surroundingParticipants;
}

/// state から `MatchmakingPage` の表示配置を導出する拡張です。
extension MatchmakingPageStateLayoutExtension on MatchmakingPageState {
  /// 自分を中央へ寄せ、残りを backend 返却順のまま周囲へ並べます。
  MatchmakingParticipantLayout get participantLayout {
    final currentUserId = this.currentUserId;
    if (currentUserId == null) {
      return MatchmakingParticipantLayout(
        centerParticipant: null,
        surroundingParticipants: participants
            .take(_maxSurroundingParticipantCount)
            .toList(growable: false),
      );
    }

    final centerIndex = participants.indexWhere(
      (participant) => participant.userId == currentUserId,
    );
    if (centerIndex < 0) {
      return MatchmakingParticipantLayout(
        centerParticipant: null,
        surroundingParticipants: participants
            .take(_maxSurroundingParticipantCount)
            .toList(growable: false),
      );
    }

    return MatchmakingParticipantLayout(
      centerParticipant: participants[centerIndex],
      surroundingParticipants: [
        ...participants.take(centerIndex),
        ...participants.skip(centerIndex + 1),
      ].take(_maxSurroundingParticipantCount).toList(growable: false),
    );
  }
}
