import 'package:freezed_annotation/freezed_annotation.dart';

part 'matched_party.freezed.dart';

/// マッチ成立後にチャット導線へ渡すパーティ情報の正規モデルです。
@freezed
abstract class MatchedParty with _$MatchedParty {
  const MatchedParty._();

  /// [partyId] は backend の `party_id` と同一の識別子です。
  ///
  /// [participants] は backend の返却順を維持した参加者一覧です。
  const factory MatchedParty({
    required String partyId,
    required List<MatchedPartyParticipant> participants,
  }) = _MatchedParty;
}

/// マッチ成立後のパーティ参加者を表す正規モデルです。
@freezed
abstract class MatchedPartyParticipant with _$MatchedPartyParticipant {
  const MatchedPartyParticipant._();

  /// [avatarImageUrl] は未設定時に `null` を取ります。
  ///
  /// 自分ユーザー判定や画像 preload 状態は domain に持ち込みません。
  const factory MatchedPartyParticipant({
    required String userId,
    required String name,
    String? avatarImageUrl,
  }) = _MatchedPartyParticipant;
}
