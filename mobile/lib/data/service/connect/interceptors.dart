import 'dart:developer' as dev;

import 'package:connectrpc/connect.dart' as connect;
import 'package:flutter/foundation.dart';

/// リクエスト送信とレスポンス受信を `dart:developer` ログに記録する interceptor。
///
/// Unary RPC:
///   - リクエスト送信時に `→ <request.url>  <message>` を記録する。
///
/// エラー:
///   - `ConnectException` は code と message を記録する。
///   - その他の例外は exception.runtimeType を記録する。
///   - 記録後は元の例外を再 throw するため、呼び出し側の挙動は変わらない。
///
/// Streaming RPC は request body を消費せずに記録するため、各送信 message ごとに
/// `→ <request.url>  <message>` を記録する。
/// レスポンスの status code / headers は HTTP client wrapper 側で記録する。
///
/// ログは `dart:developer` の `log` 関数で出力し、name は `'connect'` とする。
/// Flutter DevTools の Logging タブや flutter run のコンソールで確認できる。
connect.Interceptor createLoggingInterceptor() {
  return <I extends Object, O extends Object>(next) {
    return (request) async {
      final url = request.url;

      final wrappedRequest = _wrapRequest(url, request);

      try {
        final response = await next(wrappedRequest);
        return _wrapResponse(url, response);
      } on connect.ConnectException catch (e, st) {
        dev.log(
          '✗ $url  [${e.code.name}] ${e.message}',
          error: e,
          stackTrace: st,
          name: 'connect',
        );
        rethrow;
      } catch (e, st) {
        dev.log(
          '✗ $url  ${e.runtimeType}',
          error: e,
          stackTrace: st,
          name: 'connect',
        );
        rethrow;
      }
    };
  };
}

/// debug 時だけ Connect request の送信内容を `debugPrint` に出力する interceptor。
///
/// `dart:developer` ログとは別に、手元で baseUrl / path / headers を確認したい時に使う。
connect.Interceptor createConnectDebugLoggingInterceptor() {
  return <I extends Object, O extends Object>(next) {
    return (request) async {
      if (!kDebugMode) {
        return next(request);
      }

      _debugPrintConnectRequest(request);

      try {
        return await next(request);
      } on Object catch (error) {
        _debugPrintConnectFailure(request, error);
        rethrow;
      }
    };
  };
}

connect.Request<I, O> _wrapRequest<I, O>(
  String url,
  connect.Request<I, O> request,
) {
  switch (request) {
    case connect.UnaryRequest<I, O>(:final message):
      dev.log('→ $url  $message', name: 'connect');
      return request;
    case connect.StreamRequest<I, O>(:final message):
      return connect.StreamRequest<I, O>(
        request.spec,
        request.url,
        request.headers,
        message.map((nextMessage) {
          dev.log('→ $url  $nextMessage', name: 'connect');
          return nextMessage;
        }),
        request.signal,
      );
  }
}

connect.Response<I, O> _wrapResponse<I, O>(
  String url,
  connect.Response<I, O> response,
) {
  switch (response) {
    case connect.UnaryResponse<I, O>():
      return response;
    case connect.StreamResponse<I, O>():
      return connect.StreamResponse<I, O>(
        response.spec,
        response.headers,
        response.message.handleError((Object error, StackTrace st) {
          dev.log(
            '✗ $url  stream error: ${error.runtimeType}',
            error: error,
            stackTrace: st,
            name: 'connect',
          );
          Error.throwWithStackTrace(error, st);
        }),
        response.trailers,
      );
  }
}

void _debugPrintConnectRequest<I extends Object, O extends Object>(
  connect.Request<I, O> request,
) {
  final uri = Uri.parse(request.url);
  final path = uri.hasQuery ? '${uri.path}?${uri.query}' : uri.path;

  final lines = <String>[
    'Connect request',
    'procedure: ${request.spec.procedure}',
    'baseUrl: ${uri.origin}',
    'path: $path',
    'headers:',
    ..._formatRequestHeaders(request.headers),
  ];

  debugPrint(lines.join('\n'));
}

void _debugPrintConnectFailure<I extends Object, O extends Object>(
  connect.Request<I, O> request,
  Object error,
) {
  final lines = <String>[
    'Connect request failed',
    'procedure: ${request.spec.procedure}',
    'error: $error',
  ];

  debugPrint(lines.join('\n'));
}

List<String> _formatRequestHeaders(connect.Headers headers) {
  final groupedHeaders = <String, List<String>>{};

  for (final (:name, :value) in headers.entries) {
    groupedHeaders.putIfAbsent(name, () => <String>[]).add(value);
  }

  final names = groupedHeaders.keys.toList()..sort();

  return names
      .map((name) {
        final values = groupedHeaders[name]!;
        final maskedValues = switch (name) {
          'authorization' => const <String>['***'],
          _ => values,
        };

        return '$name: ${maskedValues.join(', ')}';
      })
      .toList(growable: false);
}
