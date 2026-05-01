import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:meshica_mobile_app/domain/model/chat_message.dart';

part 'message_events_state.freezed.dart';

/// ログイン中ユーザー向けメッセージイベント購読の接続状態です。
enum MessageEventsStatus {
  idle,
  connecting,
  connected,
  reconnecting,
}

/// アプリ内で共有するメッセージイベント購読状態です。
@freezed
abstract class MessageEventsState with _$MessageEventsState {
  const MessageEventsState._();

  /// 受信した message event を区別するためのローカル連番です。
  /// 同じ内容の message が連続しても listener が新規 event として扱えるよう、
  /// event 受信ごとに 1 増やします
  const factory MessageEventsState({
    @Default(MessageEventsStatus.idle) MessageEventsStatus status,
    ChatMessage? latestMessage,
    @Default(0) int eventSequence,
  }) = _MessageEventsState;
}
