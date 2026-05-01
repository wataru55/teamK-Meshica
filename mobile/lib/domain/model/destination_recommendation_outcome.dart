/// 目的地レコメンド要求の terminal status を mobile 内部向けに正規化した結果です。
enum DestinationRecommendationOutcome {
  /// 推薦結果の bot メッセージ作成まで完了しました。
  succeeded,

  /// backend 側で処理失敗を示す bot メッセージを作成する想定の完了状態です。
  failed,

  /// party 単位のリクエスト制限により、backend が bot メッセージで通知する状態です。
  rateLimited,

  /// 推薦結果 0 件を backend が bot メッセージで通知する状態です。
  noDestinationFound,
}
