import 'package:connectrpc/connect.dart' as connect;
import 'package:connectrpc/http2.dart' as http2;
import 'package:connectrpc/protobuf.dart';
import 'package:connectrpc/protocol/connect.dart' as protocol;

/// Connect transport で共通利用する HTTP/2 クライアントを作る。
connect.HttpClient createConnectHttpClient() {
  return http2.createHttpClient();
}

/// 共通 codec と interceptor を使う Connect transport を組み立てる。
connect.Transport createConnectTransport({
  required String baseUrl,
  required connect.HttpClient httpClient,
  List<connect.Interceptor> interceptors = const <connect.Interceptor>[],
}) {
  return protocol.Transport(
    baseUrl: baseUrl,
    codec: const ProtoCodec(),
    httpClient: httpClient,
    interceptors: interceptors,
  );
}

/// 各リクエストに共通 header と任意の Bearer token を付与する。
connect.Interceptor createDefaultHeadersInterceptor({
  Map<String, String> defaultHeaders = const <String, String>{},
  String? bearerToken,
}) {
  return <I extends Object, O extends Object>(next) {
    return (request) {
      for (final entry in defaultHeaders.entries) {
        if (request.headers.get(entry.key) != null) {
          continue;
        }
        request.headers.set(entry.key, [entry.value]);
      }

      if (bearerToken != null &&
          bearerToken.isNotEmpty &&
          request.headers.get('authorization') == null) {
        request.headers.set('authorization', ['Bearer $bearerToken']);
      }

      return next(request);
    };
  };
}
