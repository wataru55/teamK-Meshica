import 'package:flutter/material.dart';
import 'package:meshica_mobile_app/core/theme/app_color_tokens.dart';
import 'package:meshica_mobile_app/presentation/components/profile_image_icon.dart';

/// メッセージ一覧を描画するチャット本文エリアです。
class ChatMessageList extends StatelessWidget {
  const ChatMessageList({
    super.key,
    this.incomingSenderImageUrl,
    this.onIncomingSenderPressed,
  });

  final String? incomingSenderImageUrl;
  final VoidCallback? onIncomingSenderPressed;

  static const _messages = <_ChatMessageData>[
    _ChatMessageData.incoming('よろしくお願いします！'),
    _ChatMessageData.outgoing('よろしくお願いします！'),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 28, 16, 24),
      itemCount: _messages.length,
      itemBuilder: (context, index) {
        final message = _messages[index];
        return switch (message.type) {
          _ChatMessageType.incoming => ChatIncomingMessage(
            message: message.body,
            senderImageUrl: incomingSenderImageUrl,
            onSenderPressed: onIncomingSenderPressed,
          ),
          _ChatMessageType.outgoing => ChatOutgoingMessage(
            message: message.body,
          ),
        };
      },
      separatorBuilder: (_, index) => const SizedBox(height: 32),
    );
  }
}

enum _ChatMessageType { incoming, outgoing }

class _ChatMessageData {
  const _ChatMessageData(this.type, this.body);

  const _ChatMessageData.incoming(String body)
    : this(_ChatMessageType.incoming, body);

  const _ChatMessageData.outgoing(String body)
    : this(_ChatMessageType.outgoing, body);

  final _ChatMessageType type;
  final String body;
}

/// 左側に表示する受信メッセージの吹き出しです。
class ChatIncomingMessage extends StatelessWidget {
  const ChatIncomingMessage({
    super.key,
    required this.message,
    this.senderImageUrl,
    this.onSenderPressed,
  });

  final String message;
  final String? senderImageUrl;
  final VoidCallback? onSenderPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textStyle = Theme.of(context).textTheme.bodyLarge?.copyWith(
      fontSize: 14,
      fontWeight: FontWeight.w400,
      height: 1.6,
      color: colors.heading,
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _IncomingSenderAvatar(
          imageUrl: senderImageUrl,
          onPressed: onSenderPressed,
        ),
        const SizedBox(width: 12),
        Flexible(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: colors.surfaceMuted.withValues(alpha: 0.72),
              borderRadius: const BorderRadius.only(
                topRight: Radius.circular(32),
                bottomLeft: Radius.circular(32),
                bottomRight: Radius.circular(32),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 15, 16, 16),
              child: Text(message, style: textStyle),
            ),
          ),
        ),
      ],
    );
  }
}

class _IncomingSenderAvatar extends StatelessWidget {
  const _IncomingSenderAvatar({this.imageUrl, this.onPressed});

  static const _avatarSize = 40.0;

  final String? imageUrl;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final avatar = ProfileImageIcon(size: _avatarSize, imageUrl: imageUrl);

    if (onPressed == null) {
      return avatar;
    }

    return Semantics(
      button: true,
      enabled: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onPressed,
        child: avatar,
      ),
    );
  }
}

/// 右側に表示する自分の送信メッセージ吹き出しです。
class ChatOutgoingMessage extends StatelessWidget {
  const ChatOutgoingMessage({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textStyle = Theme.of(context).textTheme.bodyLarge?.copyWith(
      fontSize: 14,
      fontWeight: FontWeight.w400,
      height: 1.45,
      color: colors.onBrandPrimary,
    );

    return Align(
      alignment: Alignment.centerRight,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.brandPrimary,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(32),
            bottomLeft: Radius.circular(32),
            bottomRight: Radius.circular(32),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 17, 16),
          child: Text(message, style: textStyle),
        ),
      ),
    );
  }
}
