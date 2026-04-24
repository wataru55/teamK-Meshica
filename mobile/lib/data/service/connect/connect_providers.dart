import 'package:connectrpc/connect.dart' as connect;
import 'package:connectrpc/protobuf.dart';
import 'package:flutter/foundation.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:meshica_mobile_app/core/config/app_config.dart';
import 'package:meshica_mobile_app/data/service/connect/interceptors.dart';
import 'package:meshica_mobile_app/data/service/connect/transport.dart';

const _meshicaClientTypeHeaderName = 'x-meshica-client-type';

// TODO(miura): tokenの仕様が決まってないのでここに仮置き
final connectAuthTokenProvider = Provider<String?>((ref) {
  return null;
});

/// Unary RPC 向けの HTTP/2 クライアント。
///
/// keepalive PING は送らず、リクエストが走った時だけ接続を使う。
final _connectUnaryHttpClientProvider = Provider<connect.HttpClient>((ref) {
  return createConnectHttpClient();
});

/// Server streaming RPC 向けの HTTP/2 クライアント。
///
/// long-lived stream を張り続けても中間経路に idle 切断されないよう
/// keepalive PING を送る設定で作る。
final _connectStreamingHttpClientProvider = Provider<connect.HttpClient>((ref) {
  return createStreamingConnectHttpClient();
});

/// Unary RPC 向けの Connect transport。
///
/// Streaming 側と HTTP/2 connection を共有しないため、streaming が
/// CONNECT_ERROR などで terminate されても unary は巻き添えにならない。
final connectUnaryTransportProvider = Provider<connect.Transport>((ref) {
  final httpClient = ref.watch(_connectUnaryHttpClientProvider);
  final bearerToken = ref.watch(connectAuthTokenProvider);

  return createConnectTransport(
    baseUrl: AppConfig.apiBaseUrl,
    httpClient: httpClient,
    codec: const JsonCodec(),
    interceptors: _createConnectInterceptors(
      bearerToken: bearerToken,
      clientType: resolveConnectClientType(defaultTargetPlatform),
    ),
  );
});

/// Server streaming RPC 向けの Connect transport。
///
/// keepalive PING で接続活性を維持する。
final connectStreamingTransportProvider = Provider<connect.Transport>((ref) {
  final httpClient = ref.watch(_connectStreamingHttpClientProvider);
  final bearerToken = ref.watch(connectAuthTokenProvider);

  return createConnectTransport(
    baseUrl: AppConfig.apiBaseUrl,
    httpClient: httpClient,
    codec: const JsonCodec(),
    interceptors: _createConnectInterceptors(
      bearerToken: bearerToken,
      clientType: resolveConnectClientType(defaultTargetPlatform),
    ),
  );
});

/// Flutter の target platform を Meshica API に送るクライアント種別へ変換します。
String? resolveConnectClientType(TargetPlatform targetPlatform) {
  return switch (targetPlatform) {
    TargetPlatform.iOS => 'ios',
    TargetPlatform.android => 'android',
    _ => null,
  };
}

/// Connect RPC に共通付与する header を作ります。
Map<String, String> createConnectDefaultHeaders({required String? clientType}) {
  return <String, String>{
    'content-type': 'application/json',
    if (clientType != null && clientType.isNotEmpty)
      _meshicaClientTypeHeaderName: clientType,
  };
}

List<connect.Interceptor> _createConnectInterceptors({
  required String? bearerToken,
  required String? clientType,
}) {
  return [
    createLoggingInterceptor(),
    createDefaultHeadersInterceptor(
      defaultHeaders: createConnectDefaultHeaders(clientType: clientType),
      bearerToken: bearerToken,
    ),
    createConnectDebugLoggingInterceptor(),
  ];
}
