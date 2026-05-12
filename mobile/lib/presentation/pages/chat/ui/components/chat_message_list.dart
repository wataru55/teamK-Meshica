import 'package:flutter/material.dart';
import 'package:meshica_mobile_app/domain/model/chat_message.dart';
import 'package:meshica_mobile_app/domain/model/chat_participant.dart';
import 'package:meshica_mobile_app/i18n/strings.g.dart';
import 'package:meshica_mobile_app/presentation/pages/chat/extension/chat_message_ui_ex.dart';
import 'package:meshica_mobile_app/presentation/pages/chat/ui/components/chat_message_bubble.dart';

/// メッセージ一覧を描画するチャット本文エリアです。
class ChatMessageList extends StatelessWidget {
  const ChatMessageList({
    super.key,
    required this.messages,
    required this.participantsByUserId,
    required this.scrollController,
    this.onParticipantPressed,
    this.onUrlPressed,
  });

  final List<ChatMessage> messages;
  final Map<String, ChatParticipant> participantsByUserId;
  final ScrollController scrollController;
  final ValueChanged<String>? onParticipantPressed;
  final ValueChanged<Uri>? onUrlPressed;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      controller: scrollController,
      reverse: true,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.manual,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      itemCount: messages.length,
      itemBuilder: (context, index) {
        final messageIndex = messages.length - 1 - index;
        final message = messages[messageIndex];
        final participant = participantsByUserId[message.senderId];
        final launchUri = message.contentLaunchUri;
        final onContentPressed = launchUri == null || onUrlPressed == null
            ? null
            : () => onUrlPressed!(launchUri);

        if (!message.isBot && message.isMine) {
          return ChatOutgoingMessage(
            key: ValueKey(message.messageId),
            message: message.content,
            sentTimeLabel: message.sentTimeLabel,
            contentKind: message.contentKind,
            ogpImageUrl: message.normalizedOgpImageUrl,
            ogpImageDescription: message.normalizedOgpImageDescription,
            onUrlPressed: onUrlPressed,
            onContentPressed: onContentPressed,
          );
        }

        final isBot = message.isBot;
        return ChatIncomingMessage(
          key: ValueKey(message.messageId),
          message: message.content,
          sentTimeLabel: message.sentTimeLabel,
          contentKind: message.contentKind,
          senderName: isBot ? context.t.chat.botName : participant?.name,
          senderImageUrl: isBot ? null : participant?.avatarImageUrl,
          senderAssetImagePath: isBot
              ? ChatMessageUIEx.botAvatarAssetPath
              : null,
          isBot: isBot,
          ogpImageUrl: message.normalizedOgpImageUrl,
          ogpImageDescription: message.normalizedOgpImageDescription,
          onUrlPressed: onUrlPressed,
          onContentPressed: onContentPressed,
          onSenderPressed: onParticipantPressed == null || isBot
              ? null
              : () => onParticipantPressed!(message.senderId),
        );
      },
      separatorBuilder: (_, _) => const SizedBox(height: 18),
    );
  }
}
