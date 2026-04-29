import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:meshica_mobile_app/domain/model/chat_message.dart';
import 'package:meshica_mobile_app/domain/model/chat_participant.dart';

part 'chat_page_state.freezed.dart';

/// チャットの購読接続状態です。
enum ChatStreamStatus {
  connecting,
  connected,
  reconnecting,
}

/// メッセージ一覧の直近更新種別です。
enum ChatMessageListUpdateSource {
  initialLoad,
  appended,
  prepended,
  unchanged,
}

/// `ChatPage` の描画に必要な状態をまとめた page state です。
@freezed
abstract class ChatPageState with _$ChatPageState {
  const ChatPageState._();

  /// [messages] は UI 描画用の時系列順、[participants] は参加メンバー一覧です。
  const factory ChatPageState({
    required String partyId,
    required String currentUserId,
    @Default(<ChatMessage>[]) List<ChatMessage> messages,
    @Default(<ChatParticipant>[]) List<ChatParticipant> participants,
    @Default(false) bool isSending,
    @Default(false) bool isLoadingMore,
    @Default(false) bool hasReachedOldest,
    @Default(ChatStreamStatus.connecting) ChatStreamStatus streamStatus,
    @Default(ChatMessageListUpdateSource.unchanged)
    ChatMessageListUpdateSource messageListUpdateSource,
    Object? sendError,
    Object? loadMoreError,
  }) = _ChatPageState;

  /// 参加メンバーを userId で引ける Map です。
  Map<String, ChatParticipant> get participantsByUserId {
    return <String, ChatParticipant>{
      for (final participant in participants) participant.userId: participant,
    };
  }

  /// まだ会話履歴が 1 件もない状態かどうかです。
  bool get isEmpty => messages.isEmpty;

  /// stream の再接続中表示を出すかどうかです。
  bool get isStreamReconnecting =>
      streamStatus == ChatStreamStatus.reconnecting;

  /// 過去メッセージの追加取得を開始できるかどうかです。
  bool get canLoadMore =>
      !isLoadingMore && !hasReachedOldest && messages.isNotEmpty;
}
