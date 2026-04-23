import 'package:meshica_mobile_app/data/service/connect/generated/public/interaction/v1/interaction.pb.dart';

/// 履歴一覧取得 API の入出力を扱う service 契約です。
abstract interface class HistoryApiService {
  /// 履歴一覧を取得します。
  Future<ListPartiesResponse> listParties(ListPartiesRequest request);
}
