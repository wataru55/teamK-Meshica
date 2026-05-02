import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

/// チャット本文を URL リンクつきで描画します。
class ChatMessageText extends HookWidget {
  const ChatMessageText({
    super.key,
    required this.message,
    required this.style,
    required this.linkStyle,
    this.onUrlPressed,
  });

  final String message;
  final TextStyle? style;
  final TextStyle? linkStyle;
  final ValueChanged<Uri>? onUrlPressed;

  @override
  Widget build(BuildContext context) {
    final links = useMemoized(() => _extractLinks(message), [message]);
    final recognizers = useMemoized(
      () => [
        for (final link in links)
          TapGestureRecognizer()
            ..onTap = () {
              onUrlPressed?.call(link.uri);
            },
      ],
      [links, onUrlPressed],
    );

    useEffect(() {
      return () {
        for (final recognizer in recognizers) {
          recognizer.dispose();
        }
      };
    }, [recognizers]);

    if (links.isEmpty) {
      return SelectableText(message, style: style);
    }

    return SelectableText.rich(
      TextSpan(children: _buildTextSpans(links, recognizers)),
      style: style,
    );
  }

  List<InlineSpan> _buildTextSpans(
    List<_MessageLinkRange> links,
    List<TapGestureRecognizer> recognizers,
  ) {
    final spans = <InlineSpan>[];
    var cursor = 0;

    for (var index = 0; index < links.length; index += 1) {
      final link = links[index];
      if (cursor < link.start) {
        spans.add(TextSpan(text: message.substring(cursor, link.start)));
      }

      spans.add(
        TextSpan(
          text: message.substring(link.start, link.end),
          style: linkStyle,
          recognizer: onUrlPressed == null ? null : recognizers[index],
        ),
      );
      cursor = link.end;
    }

    if (cursor < message.length) {
      spans.add(TextSpan(text: message.substring(cursor)));
    }

    return spans;
  }
}

final _urlCandidatePattern = RegExp(
  r'(?:https?:\/\/|www\.)[^\s<>"\u3000]+',
  caseSensitive: false,
);

const _trailingUrlPunctuation = <String>{
  '.',
  ',',
  ':',
  ';',
  '!',
  '?',
  ')',
  ']',
  '}',
  '、',
  '。',
  '，',
  '．',
  '：',
  '；',
  '！',
  '？',
  '）',
  '］',
  '｝',
  '」',
  '』',
  '】',
};

List<_MessageLinkRange> _extractLinks(String message) {
  return [
    for (final match in _urlCandidatePattern.allMatches(message))
      ?_resolveLinkRange(message, match),
  ];
}

_MessageLinkRange? _resolveLinkRange(String message, RegExpMatch match) {
  var end = match.end;
  while (match.start < end &&
      _trailingUrlPunctuation.contains(message.substring(end - 1, end))) {
    end -= 1;
  }

  if (match.start == end) {
    return null;
  }

  final displayUrl = message.substring(match.start, end);
  final launchUrl = displayUrl.toLowerCase().startsWith(RegExp(r'https?://'))
      ? displayUrl
      : 'https://$displayUrl';
  final uri = Uri.tryParse(launchUrl);
  if (uri == null || !_isSupportedWebUri(uri)) {
    return null;
  }

  return _MessageLinkRange(start: match.start, end: end, uri: uri);
}

bool _isSupportedWebUri(Uri uri) {
  final scheme = uri.scheme.toLowerCase();
  return (scheme == 'http' || scheme == 'https') && uri.host.isNotEmpty;
}

final class _MessageLinkRange {
  const _MessageLinkRange({
    required this.start,
    required this.end,
    required this.uri,
  });

  final int start;
  final int end;
  final Uri uri;
}
