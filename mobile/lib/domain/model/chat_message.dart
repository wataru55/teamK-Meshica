import 'package:freezed_annotation/freezed_annotation.dart';

part 'chat_message.freezed.dart';

/// チャット画面で扱う単一メッセージの正規モデルです。
@freezed
abstract class ChatMessage with _$ChatMessage {
  const ChatMessage._();

  /// [sentAt] は送信日時、[lastUpdatedAt] は最終更新日時を表す UTC 時刻です。
  ///
  /// [isMine] はログイン中ユーザー ID と [senderId] の比較結果を保持します。
  const factory ChatMessage({
    required String messageId,
    required String partyId,
    required String senderId,
    required String content,
    required DateTime sentAt,
    required DateTime lastUpdatedAt,
    required bool isMine,
  }) = _ChatMessage;
}
