import 'package:flutter/material.dart';
import 'package:meshica_mobile_app/core/theme/app_color_tokens.dart';
import 'package:meshica_mobile_app/presentation/components/profile_image_icon.dart';
import 'package:meshica_mobile_app/presentation/pages/chat/ui/components/chat_message_text.dart';

/// 左側に表示する受信メッセージの吹き出しです。
class ChatIncomingMessage extends StatelessWidget {
  const ChatIncomingMessage({
    super.key,
    required this.message,
    required this.sentTimeLabel,
    this.senderName,
    this.senderImageUrl,
    this.onSenderPressed,
    this.onUrlPressed,
  });

  final String message;
  final String sentTimeLabel;
  final String? senderName;
  final String? senderImageUrl;
  final VoidCallback? onSenderPressed;
  final ValueChanged<Uri>? onUrlPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textStyle = _chatMessageTextStyle(context, color: colors.heading);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _IncomingSenderAvatar(
          imageUrl: senderImageUrl,
          onPressed: onSenderPressed,
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _MessageSenderName(label: senderName),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Flexible(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: colors.surfaceMuted.withValues(alpha: 0.72),
                        borderRadius: const BorderRadius.only(
                          topRight: Radius.circular(16),
                          bottomLeft: Radius.circular(16),
                          bottomRight: Radius.circular(16),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        child: ChatMessageText(
                          message: message,
                          style: textStyle,
                          linkStyle: textStyle?.copyWith(
                            color: colors.brandPrimary,
                            fontWeight: FontWeight.w700,
                            decoration: TextDecoration.underline,
                            decorationColor: colors.brandPrimary,
                          ),
                          onUrlPressed: onUrlPressed,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  _MessageSentTime(label: sentTimeLabel),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _IncomingSenderAvatar extends StatelessWidget {
  const _IncomingSenderAvatar({this.imageUrl, this.onPressed});

  static const _avatarSize = 36.0;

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
  const ChatOutgoingMessage({
    super.key,
    required this.message,
    required this.sentTimeLabel,
    this.onUrlPressed,
  });

  final String message;
  final String sentTimeLabel;
  final ValueChanged<Uri>? onUrlPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textStyle = _chatMessageTextStyle(
      context,
      color: colors.onBrandPrimary,
    );

    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Flexible(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _MessageSentTime(label: sentTimeLabel),
                  const SizedBox(width: 4),
                  Flexible(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: colors.brandPrimary,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(16),
                          bottomLeft: Radius.circular(16),
                          bottomRight: Radius.circular(16),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        child: ChatMessageText(
                          message: message,
                          style: textStyle,
                          linkStyle: textStyle?.copyWith(
                            fontWeight: FontWeight.w700,
                            decoration: TextDecoration.underline,
                            decorationColor: colors.onBrandPrimary,
                          ),
                          onUrlPressed: onUrlPressed,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MessageSenderName extends StatelessWidget {
  const _MessageSenderName({required this.label});

  final String? label;

  @override
  Widget build(BuildContext context) {
    final name = label;
    if (name == null || name.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(
        name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: _messageSenderNameTextStyle(context),
      ),
    );
  }
}

class _MessageSentTime extends StatelessWidget {
  const _MessageSentTime({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Text(label, style: _messageMetaTextStyle(context)),
    );
  }
}

TextStyle? _chatMessageTextStyle(BuildContext context, {required Color color}) {
  return Theme.of(context).textTheme.bodyLarge?.copyWith(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.6,
    color: color,
  );
}

TextStyle? _messageSenderNameTextStyle(BuildContext context) {
  final colors = context.appColors;

  return Theme.of(context).textTheme.bodySmall?.copyWith(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    height: 1,
    color: colors.heading.withValues(alpha: 0.74),
  );
}

TextStyle? _messageMetaTextStyle(BuildContext context) {
  final colors = context.appColors;

  return Theme.of(context).textTheme.bodySmall?.copyWith(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    height: 1,
    color: colors.fieldHint,
  );
}
