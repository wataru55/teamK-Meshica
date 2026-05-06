import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:meshica_mobile_app/core/theme/app_color_tokens.dart';
import 'package:meshica_mobile_app/presentation/components/profile_image_icon.dart';
import 'package:meshica_mobile_app/presentation/pages/chat/extension/chat_message_ui_ex.dart';
import 'package:meshica_mobile_app/presentation/pages/chat/ui/components/chat_message_text.dart';

/// 左側に表示する受信メッセージの吹き出しです。
class ChatIncomingMessage extends StatelessWidget {
  const ChatIncomingMessage({
    super.key,
    required this.message,
    required this.sentTimeLabel,
    this.contentKind = ChatMessageContentKind.text,
    this.senderName,
    this.senderImageUrl,
    this.senderAssetImagePath,
    this.isBot = false,
    this.ogpImageUrl,
    this.ogpImageDescription,
    this.onSenderPressed,
    this.onUrlPressed,
    this.onContentPressed,
  });

  final String message;
  final String sentTimeLabel;
  final ChatMessageContentKind contentKind;
  final String? senderName;
  final String? senderImageUrl;
  final String? senderAssetImagePath;
  final bool isBot;
  final String? ogpImageUrl;
  final String? ogpImageDescription;
  final VoidCallback? onSenderPressed;
  final ValueChanged<Uri>? onUrlPressed;
  final VoidCallback? onContentPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textColor = isBot ? colors.onAccent : colors.heading;
    final linkColor = isBot ? colors.onAccent : colors.brandPrimary;
    final textStyle = _chatMessageTextStyle(context, color: textColor);
    final bubbleColor = isBot
        ? colors.accent
        : colors.surfaceMuted.withValues(alpha: 0.72);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _IncomingSenderAvatar(
          imageUrl: senderImageUrl,
          assetImagePath: senderAssetImagePath,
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
                        color: bubbleColor,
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
                        child: _MessageBubbleContent(
                          message: message,
                          contentKind: contentKind,
                          ogpImageUrl: ogpImageUrl,
                          ogpImageDescription: ogpImageDescription,
                          style: textStyle,
                          linkStyle: textStyle?.copyWith(
                            color: linkColor,
                            fontWeight: FontWeight.w700,
                            decoration: TextDecoration.underline,
                            decorationColor: linkColor,
                          ),
                          onUrlPressed: onUrlPressed,
                          onContentPressed: onContentPressed,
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
  const _IncomingSenderAvatar({
    this.imageUrl,
    this.assetImagePath,
    this.onPressed,
  });

  static const _avatarSize = 36.0;

  final String? imageUrl;
  final String? assetImagePath;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final avatar = assetImagePath == null
        ? ProfileImageIcon(size: _avatarSize, imageUrl: imageUrl)
        : _AssetSenderAvatar(
            assetImagePath: assetImagePath!,
            size: _avatarSize,
          );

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

class _AssetSenderAvatar extends StatelessWidget {
  const _AssetSenderAvatar({
    required this.assetImagePath,
    required this.size,
  });

  final String assetImagePath;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: colors.backgroundTop, width: 2),
        ),
        child: Padding(
          padding: const EdgeInsets.all(2),
          child: ClipOval(
            child: Image.asset(assetImagePath, fit: BoxFit.cover),
          ),
        ),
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
    this.contentKind = ChatMessageContentKind.text,
    this.ogpImageUrl,
    this.ogpImageDescription,
    this.onUrlPressed,
    this.onContentPressed,
  });

  final String message;
  final String sentTimeLabel;
  final ChatMessageContentKind contentKind;
  final String? ogpImageUrl;
  final String? ogpImageDescription;
  final ValueChanged<Uri>? onUrlPressed;
  final VoidCallback? onContentPressed;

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
                        child: _MessageBubbleContent(
                          message: message,
                          contentKind: contentKind,
                          ogpImageUrl: ogpImageUrl,
                          ogpImageDescription: ogpImageDescription,
                          style: textStyle,
                          linkStyle: textStyle?.copyWith(
                            fontWeight: FontWeight.w700,
                            decoration: TextDecoration.underline,
                            decorationColor: colors.onBrandPrimary,
                          ),
                          onUrlPressed: onUrlPressed,
                          onContentPressed: onContentPressed,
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

class _MessageBubbleContent extends StatelessWidget {
  const _MessageBubbleContent({
    required this.message,
    required this.contentKind,
    required this.style,
    required this.linkStyle,
    this.ogpImageUrl,
    this.ogpImageDescription,
    this.onUrlPressed,
    this.onContentPressed,
  });

  final String message;
  final ChatMessageContentKind contentKind;
  final TextStyle? style;
  final TextStyle? linkStyle;
  final String? ogpImageUrl;
  final String? ogpImageDescription;
  final ValueChanged<Uri>? onUrlPressed;
  final VoidCallback? onContentPressed;

  @override
  Widget build(BuildContext context) {
    return switch (contentKind) {
      ChatMessageContentKind.text => ChatMessageText(
        message: message,
        style: style,
        linkStyle: linkStyle,
        onUrlPressed: onUrlPressed,
      ),
      ChatMessageContentKind.ogpTitleLink => _OgpTitleLink(
        label: ogpImageDescription ?? message,
        style: linkStyle ?? style,
        onPressed: onContentPressed,
      ),
      ChatMessageContentKind.ogpCard => _OgpCard(
        imageUrl: ogpImageUrl,
        description: ogpImageDescription ?? message,
        style: style,
        onPressed: onContentPressed,
      ),
    };
  }
}

class _OgpTitleLink extends StatelessWidget {
  const _OgpTitleLink({
    required this.label,
    required this.style,
    this.onPressed,
  });

  final String label;
  final TextStyle? style;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final text = Text(
      label,
      style: style,
      softWrap: true,
    );

    if (onPressed == null) {
      return text;
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onPressed,
      child: text,
    );
  }
}

class _OgpCard extends StatelessWidget {
  const _OgpCard({
    required this.imageUrl,
    required this.description,
    required this.style,
    this.onPressed,
  });

  final String? imageUrl;
  final String description;
  final TextStyle? style;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final resolvedImageUrl = imageUrl;
    final content = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 240),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: resolvedImageUrl == null || resolvedImageUrl.isEmpty
                  ? _OgpImageFallback(colors: colors)
                  : CachedNetworkImage(
                      imageUrl: resolvedImageUrl,
                      fit: BoxFit.cover,
                      placeholder: (context, _) {
                        return ColoredBox(color: colors.surfaceMuted);
                      },
                      errorWidget: (context, _, _) {
                        return _OgpImageFallback(colors: colors);
                      },
                    ),
            ),
          ),
          const SizedBox(height: 8),
          Text(description, style: style, softWrap: true),
        ],
      ),
    );

    if (onPressed == null) {
      return content;
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onPressed,
      child: content,
    );
  }
}

class _OgpImageFallback extends StatelessWidget {
  const _OgpImageFallback({required this.colors});

  final AppColorTokens colors;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: colors.surfaceMuted,
      child: Icon(
        Icons.image_not_supported_outlined,
        color: colors.fieldIcon,
      ),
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
