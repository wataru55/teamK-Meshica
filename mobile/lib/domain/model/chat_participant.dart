import 'package:freezed_annotation/freezed_annotation.dart';

part 'chat_participant.freezed.dart';

/// チャット参加メンバーの正規モデルです。
@freezed
abstract class ChatParticipant with _$ChatParticipant {
  const ChatParticipant._();

  /// [avatarImageUrl] は backend 契約上の参照先で、未設定時は `null` です。
  const factory ChatParticipant({
    required String userId,
    required String name,
    String? avatarImageUrl,
  }) = _ChatParticipant;
}
