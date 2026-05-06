import 'package:freezed_annotation/freezed_annotation.dart';

part 'chat_message.freezed.dart';

/// チャット画面で扱う単一メッセージの正規モデルです。
@freezed
abstract class ChatMessage with _$ChatMessage {
  const ChatMessage._();

  /// [sentAt] は送信日時、[lastUpdatedAt] は最終更新日時を表す UTC 時刻です。
  ///
  /// [isBot] が `true` の場合は、[isMine] より bot 表示を優先します。
  /// [ogpImageUrl] と [ogpImageDescription] は、URL メッセージのカード表示に
  /// 使う optional な OGP 情報です。
  const factory ChatMessage({
    required String messageId,
    required String partyId,
    required String senderId,
    @Default(false) bool isBot,
    required String content,
    String? ogpImageUrl,
    String? ogpImageDescription,
    required DateTime sentAt,
    required DateTime lastUpdatedAt,
    required bool isMine,
  }) = _ChatMessage;
}
