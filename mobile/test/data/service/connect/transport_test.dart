import 'package:connectrpc/connect.dart' as connect;
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/data/service/connect/interceptors.dart';

void main() {
  late DebugPrintCallback originalDebugPrint;
  late List<String> debugLogs;

  setUp(() {
    originalDebugPrint = debugPrint;
    debugLogs = <String>[];
    debugPrint = (message, {wrapWidth}) {
      if (message != null) {
        debugLogs.add(message);
      }
    };
  });

  tearDown(() {
    debugPrint = originalDebugPrint;
  });

  group('正常系', () {
    test('request送信時にbaseUrlとpathとheadersをdebugPrintする', () async {
      final interceptor = createConnectDebugLoggingInterceptor();
      final request = _buildRequest(
        url:
            'https://api.example.com/public.interaction.v1.InteractionService/ListParties?foo=bar',
        headersBuilder: (headers) {
          headers.set('content-type', ['application/proto']);
          headers.set('authorization', ['Bearer secret-token']);
        },
      );

      final handler = interceptor<Object, Object>(
        (connect.Request<Object, Object> request) async =>
            connect.UnaryResponse<Object, Object>(
              request.spec,
              connect.Headers(),
              Object(),
              connect.Headers(),
            ),
      );
      await handler(request);

      final joinedLogs = debugLogs.join('\n');
      expect(joinedLogs, contains('Connect request'));
      expect(
        joinedLogs,
        contains(
          'procedure: /public.interaction.v1.InteractionService/ListParties',
        ),
      );
      expect(joinedLogs, contains('baseUrl: https://api.example.com'));
      expect(
        joinedLogs,
        contains(
          'path: /public.interaction.v1.InteractionService/ListParties?foo=bar',
        ),
      );
      expect(joinedLogs, contains('content-type: application/proto'));
      expect(joinedLogs, contains('authorization: ***'));
      expect(joinedLogs, isNot(contains('secret-token')));
    });
  });

  group('異常系', () {
    test('request失敗時にerror内容をdebugPrintする', () async {
      final interceptor = createConnectDebugLoggingInterceptor();
      final request = _buildRequest(
        url:
            'https://api.example.com/public.interaction.v1.InteractionService/ListParties',
      );

      final handler = interceptor<Object, Object>((
        connect.Request<Object, Object> request,
      ) async {
        throw connect.ConnectException(connect.Code.internal, 'HTTP 404');
      });

      await expectLater(
        handler(request),
        throwsA(isA<connect.ConnectException>()),
      );

      final joinedLogs = debugLogs.join('\n');
      expect(joinedLogs, contains('Connect request failed'));
      expect(
        joinedLogs,
        contains(
          'procedure: /public.interaction.v1.InteractionService/ListParties',
        ),
      );
      expect(joinedLogs, contains('error: [internal] HTTP 404'));
    });

    test('stream request失敗時はStreamResponseのerrorとして返す', () async {
      final interceptor = createConnectDebugLoggingInterceptor();
      final request = _buildStreamRequest(
        url:
            'https://api.example.com/public.interaction.v1.InteractionService/SubscribeMyMessageEvents',
      );

      final handler = interceptor<Object, Object>((
        connect.Request<Object, Object> request,
      ) async {
        throw connect.ConnectException(connect.Code.unavailable, 'HTTP 504');
      });

      final response = await handler(request);

      expect(response, isA<connect.StreamResponse<Object, Object>>());
      final streamResponse = response as connect.StreamResponse<Object, Object>;
      await expectLater(
        streamResponse.message,
        emitsError(isA<connect.ConnectException>()),
      );
    });
  });
}

connect.UnaryRequest<Object, Object> _buildRequest({
  required String url,
  void Function(connect.Headers headers)? headersBuilder,
}) {
  final headers = connect.Headers();
  headersBuilder?.call(headers);

  return connect.UnaryRequest(
    _spec,
    url,
    headers,
    Object(),
    connect.CancelableSignal(),
  );
}

connect.StreamRequest<Object, Object> _buildStreamRequest({
  required String url,
  void Function(connect.Headers headers)? headersBuilder,
}) {
  final headers = connect.Headers();
  headersBuilder?.call(headers);

  return connect.StreamRequest(
    _streamSpec,
    url,
    headers,
    Stream<Object>.value(Object()),
    connect.CancelableSignal(),
  );
}

const _spec = connect.Spec<Object, Object>(
  '/public.interaction.v1.InteractionService/ListParties',
  connect.StreamType.unary,
  Object.new,
  Object.new,
);

const _streamSpec = connect.Spec<Object, Object>(
  '/public.interaction.v1.InteractionService/SubscribeMyMessageEvents',
  connect.StreamType.server,
  Object.new,
  Object.new,
);
