/// ログイン中ユーザーの現在のマッチメイキング状態です。
enum MatchmakingStatus {
  /// 現在はマッチメイキングへ参加していない状態です。
  none,

  /// 現在はマッチメイキング待機中の状態です。
  waiting,

  /// proto の `UNSPECIFIED` や未知値を受けた fallback 状態です。
  unknown,
}
