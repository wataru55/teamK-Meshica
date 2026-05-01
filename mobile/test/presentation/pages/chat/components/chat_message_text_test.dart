import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/presentation/pages/chat/ui/components/chat_message_text.dart';

void main() {
  Widget buildTestApp(Widget child) {
    return MaterialApp(
      home: Material(child: Center(child: child)),
    );
  }

  const textStyle = TextStyle(color: Colors.black);
  const linkStyle = TextStyle(
    color: Colors.green,
    decoration: TextDecoration.underline,
  );

  group('正常系', () {
    testWidgets('https URLをリンクとしてハイライトする', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          const ChatMessageText(
            message: '見て https://example.com/lunch。',
            style: textStyle,
            linkStyle: linkStyle,
          ),
        ),
      );

      final text = tester.widget<Text>(find.byType(Text));
      final rootSpan = text.textSpan! as TextSpan;
      final children = rootSpan.children!.cast<TextSpan>();

      expect(children[0].text, '見て ');
      expect(children[1].text, 'https://example.com/lunch');
      expect(children[1].style, linkStyle);
      expect(children[2].text, '。');
    });

    testWidgets('wwwで始まるURLはhttpsとして外部起動コールバックへ渡す', (
      tester,
    ) async {
      Uri? openedUrl;

      await tester.pumpWidget(
        buildTestApp(
          ChatMessageText(
            message: 'www.example.com',
            style: textStyle,
            linkStyle: linkStyle,
            onUrlPressed: (url) {
              openedUrl = url;
            },
          ),
        ),
      );

      await tester.tap(find.text('www.example.com'));
      await tester.pump();

      expect(openedUrl, Uri.parse('https://www.example.com'));
    });

    testWidgets('URL押下用のrecognizerを設定する', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          const ChatMessageText(
            message: 'https://example.com',
            style: textStyle,
            linkStyle: linkStyle,
            onUrlPressed: _noopUrl,
          ),
        ),
      );

      final text = tester.widget<Text>(find.byType(Text));
      final rootSpan = text.textSpan! as TextSpan;
      final linkSpan = rootSpan.children!.single as TextSpan;

      expect(linkSpan.recognizer, isA<TapGestureRecognizer>());
    });
  });

  group('異常系', () {
    testWidgets('URLを含まない本文は通常のTextとして描画する', (tester) async {
      await tester.pumpWidget(
        buildTestApp(
          const ChatMessageText(
            message: 'こんにちは',
            style: textStyle,
            linkStyle: linkStyle,
          ),
        ),
      );

      final text = tester.widget<Text>(find.byType(Text));

      expect(text.data, 'こんにちは');
      expect(text.textSpan, isNull);
    });
  });
}

void _noopUrl(Uri url) {}
