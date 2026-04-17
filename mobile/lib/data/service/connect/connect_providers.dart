import 'package:connectrpc/connect.dart' as connect;
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:meshica_mobile_app/core/config/app_config.dart';
import 'package:meshica_mobile_app/data/service/connect/transport.dart';

const _connectDefaultHeaders = <String, String>{
  'content-type': 'application/json',
};

// TODO(miura): tokenの仕様が決まってないのでここに仮置き
final connectAuthTokenProvider = Provider<String?>((ref) {
  return null;
});

final _connectHttpClientProvider = Provider<connect.HttpClient>((ref) {
  return createConnectHttpClient();
});

final connectTransportProvider = Provider<connect.Transport>((ref) {
  final httpClient = ref.watch(_connectHttpClientProvider);
  final bearerToken = ref.watch(connectAuthTokenProvider);

  return createConnectTransport(
    baseUrl: AppConfig.apiBaseUrl,
    httpClient: httpClient,
    interceptors: _createConnectInterceptors(bearerToken: bearerToken),
  );
});

List<connect.Interceptor> _createConnectInterceptors({
  required String? bearerToken,
}) {
  return [
    createDefaultHeadersInterceptor(
      defaultHeaders: _connectDefaultHeaders,
      bearerToken: bearerToken,
    ),
  ];
}
