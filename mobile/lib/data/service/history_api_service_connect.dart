import 'package:meshica_mobile_app/data/service/connect/generated/public/interaction/v1/interaction.connect.client.dart'
    as interaction_connect;
import 'package:meshica_mobile_app/data/service/connect/generated/public/interaction/v1/interaction.pb.dart';
import 'package:meshica_mobile_app/data/service/history_api_service.dart';

/// 生成済み `InteractionServiceClient` を使う履歴 API service 実装です。
class ConnectHistoryApiService implements HistoryApiService {
  const ConnectHistoryApiService(this._client);

  final interaction_connect.InteractionServiceClient _client;

  @override
  Future<ListPartiesResponse> listParties(ListPartiesRequest request) {
    return _client.listParties(request);
  }
}
