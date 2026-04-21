# StartMatchmaking RPC 実装計画（現実構成）

この文書は、`StartMatchmaking RPC` を現実的な MVP 構成で実装するための backend 実装計画をまとめる。

対象スコープは `backend/` 配下のみとする。`mobile` と `ml` の変更が必要な場合は依存として記録し、本書では backend 観点の設計に限定する。

## 参照元

- `../../wiki/MatchMaking(MM).md`
- `../../wiki/マッチメイキング仕様.md`
- `../../wiki/ERD.md`
- `../../proto/public/matchmaking/v1/matchmaking.proto`
- `../../proto/internal/matchmaking/v1/matching.proto`

## 結論

MVP の実行構成は以下とする。

- `Flutter -> Go backend` は `StartMatchmaking` の server stream を使う
- backend は API サーバーとマッチングワーカーを分離する
- マッチングワーカーは 10 秒ごとに待機ユーザーを集めて `ml` の `CreateMatches` を呼ぶ
- マッチ結果は backend が `party` と `party_membership` に永続化する
- `StartMatchmaking` の stream は DB 状態を短い間隔で確認し、自分の `party_id` を検知したら `group_id` として返して close する

MVP では WebSocket、Redis、Pub/Sub は導入しない。

## 現実構成の採用理由

- 既存 proto が `server stream` を持っており、待機画面の要求を満たせる
- 既存 infra に ECS と Aurora があるため、専用 worker を足すだけで運用できる
- API サーバー内の goroutine 定期実行は、複数インスタンス時の二重実行と責務混在のリスクが大きい
- Redis やイベント基盤なしでも MVP を成立させられる

## 処理フロー

### 1. StartMatchmaking RPC

1. Flutter が `StartMatchmaking` を呼ぶ
2. backend が auth header から認証ユーザーを解決する
3. backend が対象ユーザーの参加可否を確認する
4. 参加可能なら待機状態を作る
5. backend は stream を維持したまま、自分の `party` 所属状態を短い間隔で確認する
6. `party` が見つかったら `StartMatchmakingResponse { group_id: party_id }` を 1 回返す
7. stream を close する

### 2. マッチングワーカー

1. worker が 10 秒ごとに起動する
2. DB ロックを取得できた worker だけが処理を進める
3. `waiting` のユーザー一覧を取得する
4. ユーザー数が最小人数未満なら何もしない
5. user ids を `ml` の `CreateMatches` に gRPC で送る
6. `parties` ごとに `party` レコードを作る
7. 各 `party` に対して `party_membership` を作る
8. マッチ成立ユーザーの状態を更新する
9. チャットルームの初期化に必要な後続処理を実行する
10. transaction を commit して終了する

### 3. Flutter への返却

1. `StartMatchmaking` 実行中の backend が、自分の `party` 所属を検知する
2. `party_id` を `group_id` として Flutter に返す
3. Flutter は待機画面から結果画面またはチャット導線へ遷移する

## 状態管理方針

wiki の状態遷移は `waiting / - -> none / active` である。MVP backend でもこの形を正とする。

- ユーザーの待機中は `match_making_status = waiting`
- パーティ作成完了後は `party.status = active`
- ユーザーの `match_making_status` は `matched` を長く保持せず、最終的に `none` に戻す

理由:

- `party` の存在を真実のソースにできる
- 再接続時に `FindActivePartyByUserID` で復元しやすい
- `matched` を中間状態として長く持つ必要がない

## API 設計

### public

`proto/public/matchmaking/v1/matchmaking.proto`

- `GetMyMatchmakingStatus`
- `StartMatchmaking`
- `CancelMatchmaking`

`StartMatchmakingResponse.group_id` は MVP では `party_id` を返す。backend では「group = party」と定義して扱う。

### internal

`proto/internal/matchmaking/v1/matching.proto`

- `CreateMatches(CreateMatchesRequest) returns (CreateMatchesResponse)`

backend は `waiting` ユーザーの `user_ids` のみを ml に渡す。

## ポーリング方針

MVP では API 側で DB polling を採用する。

- `StartMatchmaking` 実行中の stream ごとに 1 秒程度で確認する
- 確認対象は「認証ユーザーが active な party に属したか」
- 検知後に `group_id` を返して stream を終了する

MVP では `LISTEN/NOTIFY` や Pub/Sub は入れない。

## ワーカー方針

ワーカーは API サーバー内 goroutine ではなく、別プロセスとして動かす。

- 同一 ECS cluster 内の別 service または別 task として動かす
- 10 秒 ticker は worker 側で持つ
- 二重実行防止のため Postgres advisory lock を使う

## エラーハンドリング

### StartMatchmaking

- すでに待機中なら重複開始を拒否するか、既存待機に attach する
- すでに active party 所属なら、その `party_id` を即返却してもよい
- stream 中に client disconnect しても、待機自体は継続可能とする

### Match Worker

- ML 呼び出し失敗時は transaction を開始しない
- DB 書き込み途中の失敗時は rollback する
- 一部ユーザーだけ更新される状態を作らない
- `unmatched_user_ids` は `waiting` 継続とする

## 必要タスク

### 1. 契約整理

- `group_id = party_id` を backend docs に明記する
- `waiting -> none + active party` を backend の正とする
- `matched` を user の長期状態として使うかどうかを確定する　ここは後で対応。一旦matchedのままの想定

### 3. Repository 実装

- 待機開始
- 待機キャンセル
- 待機ユーザー一覧取得
- user の active party 取得
- party 作成
- party_membership 作成
- 状態更新
- transaction 管理

### 4. UseCase / Service 実装

- `StartMatchmaking` 用 usecase
- `CancelMatchmaking` 用 usecase
- `GetMyMatchmakingStatus` 用 usecase
- `CreateMatches` 呼び出し service
- worker の orchestration service

### 5. Handler / RPC 実装

- public matchmaking handler を追加
- auth header から user を解決する
- server stream の待機ループを実装する
- client disconnect 時の終了条件を実装する

### 6. Worker 実装

- worker entrypoint を追加
- 10 秒 ticker を実装する
- advisory lock を取得する
- `waiting users -> ml -> party 永続化` の一連処理を transaction で実装する

### 7. ML 接続

- internal proto の Go client 生成を確認する
- ml endpoint の設定値を整理する
- timeout、retry なしの MVP 方針を明記する

### 8. チャット連携

- party 作成後の chat room 作成責務を backend に置く
- chat 初期化が未実装なら TODO として切り出す

### 9. テスト

- StartMatchmaking の正常系
- 二重 StartMatchmaking
- CancelMatchmaking
- 3 人未満でマッチ不成立
- ML 失敗時に waiting 継続
- worker 二重起動時に lock で片方だけ通ること
- party 作成後に stream が `group_id` を返すこと

## backend ディレクトリへの落とし込み案

既存の layer に合わせ、概ね以下を追加する。

- `src/domain/matchmaking/model/`
- `src/domain/matchmaking/repository/`
- `src/domain/matchmaking/service/`
- `src/domain/matchmaking/runtime/`
- `src/handler/`
- `src/usecase/`

外部接続は infrastructure に寄せる。

- DB: `src/infrastructure/database/`
- auth: `src/infrastructure/auth/`
- ml gRPC client: `src/infrastructure/...`

## 新しく必要なインフラリソース

現実構成で最低限必要なのは以下。

- `match-worker` 用 ECS task definition
- `match-worker` 用 ECS service または scheduled task
- worker 用 CloudWatch Logs
- worker から Aurora と ml に接続するための security group 設定

MVP 時点では不要。

- Redis
- SQS
- Pub/Sub
- WebSocket 専用基盤

## 未確定事項

- `match_entry` を採るか、`users.match_making_status` だけで始めるか
- `StartMatchmaking` の重複呼び出し時に即エラーを返すか、既存待機に attach するか
- stream の待機上限時間を設けるか
- party 作成と chat room 作成を同一 transaction に含めるか
- cancel 後の再参加制御をどうするか

## 推奨判断

現時点では以下を推奨する。

- 待機キューは `match_entry` で持つ
- `StartMatchmaking` は server stream をそのまま使う
- worker は別 ECS service にする
- worker の二重実行防止は advisory lock で行う
- `group_id` は `party_id` と同義で返す
- API 側通知は DB polling で始める
