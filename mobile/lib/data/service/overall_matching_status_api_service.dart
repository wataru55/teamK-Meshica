import 'package:meshica_mobile_app/data/service/connect/generated/public/matchmaking/v1/matchmaking.pb.dart';

/// サービス全体のマッチング集計値を取得する API service 契約です。
abstract interface class OverallMatchingStatusApiService {
  /// 待機人数の更新ストリームを購読します。
  Stream<SubscribeWaitingUserCountResponse> subscribeWaitingUserCount(
    SubscribeWaitingUserCountRequest request,
  );
}
