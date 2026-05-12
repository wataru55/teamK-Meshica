import 'package:meshica_mobile_app/core/format/use_date_format.dart';
import 'package:meshica_mobile_app/core/normalization/string_ex.dart';
import 'package:meshica_mobile_app/domain/model/chat_message.dart';

/// チャット吹き出し内で使うメッセージ本文の表示種別です。
enum ChatMessageContentKind {
  text,
  ogpTitleLink,
  ogpCard,
}

extension ChatMessageUIEx on ChatMessage {
  /// bot メッセージに使う固定プロフィール画像 asset です。
  static const botAvatarAssetPath = 'assets/images/bot.png';

  /// チャット本文で表示する送信時刻ラベルです。
  String get sentTimeLabel {
    final formatter = useDateFormat(AppDateFormat.hourMinute);
    return formatter.format(sentAt.toLocal());
  }

  /// OGP 画像 URL を trim し、空なら `null` として扱います。
  String? get normalizedOgpImageUrl => ogpImageUrl.trimmedNonEmptyOrNull;

  /// OGP 説明文を trim し、空なら `null` として扱います。
  String? get normalizedOgpImageDescription {
    return ogpImageDescription.trimmedNonEmptyOrNull;
  }

  /// OGP 情報に基づく吹き出し本文の表示種別です。
  ChatMessageContentKind get contentKind {
    final description = normalizedOgpImageDescription;
    if (description == null) {
      return ChatMessageContentKind.text;
    }

    final imageUrl = normalizedOgpImageUrl;
    if (imageUrl == null) {
      return ChatMessageContentKind.ogpTitleLink;
    }

    return ChatMessageContentKind.ogpCard;
  }

  /// OGP カードや店名リンクの遷移先として使う URL です。
  Uri? get contentLaunchUri {
    final rawUrl = content.trimmedNonEmptyOrNull;
    if (rawUrl == null) {
      return null;
    }

    final lowerUrl = rawUrl.toLowerCase();
    final launchUrl = lowerUrl.startsWith(RegExp(r'https?://'))
        ? rawUrl
        : lowerUrl.startsWith('www.')
        ? 'https://$rawUrl'
        : null;
    if (launchUrl == null) {
      return null;
    }

    final uri = Uri.tryParse(launchUrl);
    if (uri == null) {
      return null;
    }

    final scheme = uri.scheme.toLowerCase();
    if ((scheme != 'http' && scheme != 'https') || uri.host.isEmpty) {
      return null;
    }

    return uri;
  }
}
