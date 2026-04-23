import 'dart:developer' as dev;

import 'package:connectrpc/connect.dart' as connect;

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
