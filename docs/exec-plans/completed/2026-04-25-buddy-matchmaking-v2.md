# Buddy Matchmaking V2

## Goal

既存の `StartMatchmaking` と worker の単独ユーザー経路を残したまま、二人バディで同じ party に入る matchmaking V2 を追加する。

## Scope

- `proto/public/matchmaking/v1/matchmaking.proto`
  - `StartMatchmakingV2` を追加する。
- `backend/`
  - `StartMatchmakingV2` handler/usecase を追加する。
  - バディがある場合は、開始ユーザーと相手ユーザーを同一トランザクションで `waiting` にする。
  - worker はハードコード bool で旧経路/V2 経路を切り替える。
  - V2 経路では waiting ユーザーを single と buddy group に分けて ML に渡す。

## Non-goals

- Flutter 側の自動 `StartMatchmakingV2` 呼び出し実装はこの計画では扱わない。
- ML 側の実装変更はこの計画では扱わない。
- 既存 `StartMatchmaking` の挙動変更はしない。

## Dependencies

- ML 側は `CreateMatchesRequest.buddy_groups` を読み、buddy group を分割せず同じ party に入れる必要がある。
- backend 側は existing internal proto の `buddy_groups` に値を渡すところまでを担当する。

## Verification

- Go unit tests
- proto 生成差分の確認
