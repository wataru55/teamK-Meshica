import 'package:connectrpc/connect.dart' as connect;
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/data/service/connect/connect_providers.dart';
import 'package:meshica_mobile_app/data/service/connect/transport.dart';

void main() {
  group('正常系', () {
    test('iOSではclient type headerにiosを設定する', () {
      final headers = createConnectDefaultHeaders(
        clientType: resolveConnectClientType(TargetPlatform.iOS),
      );

      expect(headers['content-type'], 'application/json');
      expect(headers['x-meshica-client-type'], 'ios');
    });

    test('Androidではclient type headerにandroidを設定する', () {
      final headers = createConnectDefaultHeaders(
        clientType: resolveConnectClientType(TargetPlatform.android),
      );

      expect(headers['content-type'], 'application/json');
      expect(headers['x-meshica-client-type'], 'android');
    });

    test('未対応OSではclient type headerを設定しない', () {
      final headers = createConnectDefaultHeaders(
        clientType: resolveConnectClientType(TargetPlatform.macOS),
      );

      expect(headers['content-type'], 'application/json');
      expect(headers.containsKey('x-meshica-client-type'), isFalse);
    });

    test(
      'default headers interceptorがclient type headerをrequestに付与する',
      () async {
        connect.Request<String, String>? capturedRequest;
        final interceptor = createDefaultHeadersInterceptor(
          defaultHeaders: createConnectDefaultHeaders(clientType: 'ios'),
        );
        final handler = interceptor<String, String>((request) async {
          capturedRequest = request;

          return connect.UnaryResponse<String, String>(
            request.spec,
            connect.Headers(),
            'response',
            connect.Headers(),
          );
        });

        await handler(
          connect.UnaryRequest<String, String>(
            connect.Spec<String, String>(
              '/test.Service/Test',
              connect.StreamType.unary,
              () => '',
              () => '',
            ),
            'https://example.test/test.Service/Test',
            connect.Headers(),
            'request',
            connect.CancelableSignal(),
          ),
        );

        expect(capturedRequest?.headers['x-meshica-client-type'], 'ios');
      },
    );
  });
}
