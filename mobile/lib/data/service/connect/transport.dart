import 'dart:developer' as dev;

import 'package:connectrpc/connect.dart' as connect;
import 'package:connectrpc/http2.dart' as http2;
import 'package:connectrpc/protocol/connect.dart' as protocol;

/// Streaming 向け transport で利用する keepalive PING の既定値です。
///
/// server streaming の HTTP/2 stream はアイドルに見えやすく、
/// 中間経路 (CloudFront / ALB / NAT) が無通信で TCP を切り、
/// その巻き添えで stream が RST_STREAM / CONNECT_ERROR で死にます。
/// 30s 間隔の PING で接続活性を明示します。
const _streamingPingInterval = Duration(seconds: 30);
const _streamingPingTimeout = Duration(seconds: 15);

/// Connect transport で共通利用する HTTP/2 クライアントを作る。
///
/// - [pingInterval] が与えられたとき、HTTP/2 PING frame を送って
///   アイドル中の接続活性を維持します。`null` を渡すと送信しません。
/// - [pingTimeout] は PING に対する応答待ち上限で、超えると connection を
///   閉じて再接続させます。
/// - [pingIdleConnections] が `true` のとき、open stream の有無に関わらず
///   PING を送り続けます。streaming 向け transport で有効にします。
/// - [idleConnectionTimeout] は最後の request stream からこの時間以上経った
///   connection を閉じるまでの猶予です。
///
/// 引数を渡さないときは connectrpc のデフォルト (PING 未送信) に戻ります。
/// Unary / Streaming 向けで使い分ける想定です。
connect.HttpClient createConnectHttpClient({
  Duration? pingInterval,
  Duration pingTimeout = const Duration(seconds: 15),
  bool pingIdleConnections = false,
  Duration idleConnectionTimeout = const Duration(minutes: 15),
}) {
  return http2.createHttpClient(
    transport: http2.Http2ClientTransport(
      pingInterval: pingInterval,
      pingTimeout: pingTimeout,
      pingIdleConnections: pingIdleConnections,
      idleConnectionTimeout: idleConnectionTimeout,
    ),
  );
}

/// Server streaming RPC 向けの HTTP/2 クライアントを作る。
///
/// 長寿命 stream が無通信で中間経路に切られないよう、
/// idle 中でも定期的に PING を送ります。
connect.HttpClient createStreamingConnectHttpClient() {
  return createConnectHttpClient(
    pingInterval: _streamingPingInterval,
    pingTimeout: _streamingPingTimeout,
    pingIdleConnections: true,
  );
}

/// 共通 codec と interceptor を使う Connect transport を組み立てる。
connect.Transport createConnectTransport({
  required String baseUrl,
  required connect.HttpClient httpClient,
  required connect.Codec codec,
  List<connect.Interceptor> interceptors = const <connect.Interceptor>[],
}) {
  return protocol.Transport(
    baseUrl: baseUrl,
    codec: codec,
    httpClient: _createLoggingHttpClient(httpClient),
    interceptors: interceptors,
  );
}

connect.HttpClient _createLoggingHttpClient(connect.HttpClient next) {
  return (request) async {
    final response = await next(request);
    dev.log(
      '← ${response.status}  ${_formatHeaders(response.header)}',
      name: 'connect',
    );
    return response;
  };
}

String _formatHeaders(connect.Headers headers) {
  final parts = <String>[];

  for (final (:name, :value) in headers.entries) {
    if (name == 'authorization') {
      final masked = value.startsWith('Bearer ') ? 'Bearer ***' : '***';
      parts.add('$name: $masked');
      continue;
    }

    if (name == 'set-cookie') {
      parts.add('$name: ***');
      continue;
    }

    parts.add('$name: $value');
  }

  if (parts.isEmpty) {
    return '{}';
  }

  return '{${parts.join(', ')}}';
}

/// 各リクエストに共通 header と任意の Bearer token を付与する。
connect.Interceptor createDefaultHeadersInterceptor({
  Map<String, String> defaultHeaders = const <String, String>{},
  String? bearerToken,
  Future<String?> Function()? bearerTokenResolver,
}) {
  return <I extends Object, O extends Object>(next) {
    return (request) async {
      for (final entry in defaultHeaders.entries) {
        if (request.headers.get(entry.key) != null) {
          continue;
        }
        request.headers.set(entry.key, [entry.value]);
      }

      if (request.headers.get('authorization') == null) {
        final resolvedBearerToken =
            bearerToken ?? await bearerTokenResolver?.call();
        if (resolvedBearerToken != null && resolvedBearerToken.isNotEmpty) {
          request.headers.set('authorization', ['Bearer $resolvedBearerToken']);
        }
      }

      return next(request);
    };
  };
}
