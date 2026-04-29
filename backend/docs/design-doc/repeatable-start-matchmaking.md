# Repeatable StartMatchmaking Backend Design Doc

- Status: Draft
- Target area: `backend`
- Related APIs:
  - `StartMatchmaking`
  - `StartMatchmakingV2`
- Related code:
  - `backend/src/handler/matchmaking.go`
  - `backend/src/usecase/start_matchmaking.go`
  - `backend/src/usecase/start_matchmaking_v2.go`
  - `backend/src/infrastructure/matchmaking/postgres_matchmaking_repository.go`

## 1. 目的

ユーザーがマッチング成立後に再度 home へ戻り、もう一度マッチング開始ボタンを押した場合、過去に成立した party ではなく新しいマッチングを開始できるようにする。

現在は `StartMatchmaking` / `StartMatchmakingV2` の usecase 冒頭で `FindActivePartyByUserID` を呼び、認証ユーザーが所属する active party があればその `party_id` を即返している。そのため、過去の party が active のまま残っている限り、再度 Start API を叩いても新しい待機状態に入らず、前回マッチした相手の match 画面へ戻ってしまう。

## 2. 現在の挙動

### 初回

1. home にマッチング開始ボタンが表示される
2. ユーザーが `StartMatchmaking` または `StartMatchmakingV2` を呼ぶ
3. `FindActivePartyByUserID` は `nil` を返す
4. usecase が user を `waiting` にする
5. worker が party / party_memberships を作る
6. handler の polling が active party を見つけて `party_id` を返す
7. mobile は match 画面へ遷移する

### 2 回目以降

1. ユーザーが別画面へ移動し、再度 home に戻る
2. home にマッチング開始ボタンが表示される
3. ユーザーが Start API を呼ぶ
4. `FindActivePartyByUserID` が前回作成された active party を返す
5. usecase は待機開始せず、その `party_id` を即返す
6. mobile は前回の match 画面へ遷移する

## 3. 問題の定義

`parties.status = 'active'` は現状、過去に成立した chat / party を表す状態として残り続ける。一方で `StartMatchmaking` の返却条件も同じ active party の存在を使っているため、「過去の成立 party」と「今回の Start API によって成立した party」を区別できない。

今回直したいのは後者であり、過去 party や chat 履歴を消すことではない。

## 4. 採用案

Start API の 1 回の呼び出しに `requested_at` を持たせ、その時刻以降に作成された active party だけを今回のマッチ結果として扱う。

方針:

- `StartMatchmaking` / `StartMatchmakingV2` は、呼び出し開始時に `requestedAt := time.Now()` を決める
- 初回確認時も polling 時も、`created_at >= requestedAt` の active party だけを探す
- 過去の active party が存在しても、それだけでは `party_id` を返さない
- 過去の active party があっても、ユーザーを新しい matchmaking queue に入れられるようにする
- worker は従来通り新しい party / party_memberships を作る
- handler は今回の Start 呼び出し以降に作られた party を検知したら、その `party_id` を返して stream を閉じる

この案では、1 人のユーザーが複数の active party に所属できる。既存 schema も `party_memberships` に user 単位の一意制約を持っていないため、履歴 chat を残しながら新規マッチを作れる。

## 5. 変更案

### 5.1 UseCase input を明示する

現在:

```go
Execute(ctx context.Context, userID matchmakingmodel.UserID) (*matchmakingmodel.PartyID, error)
```

変更案:

```go
type StartMatchmakingInput struct {
	UserID      matchmakingmodel.UserID
	RequestedAt time.Time
}

type StartMatchmakingV2Input struct {
	UserID      matchmakingmodel.UserID
	RequestedAt time.Time
}

Execute(ctx context.Context, input StartMatchmakingInput) (*matchmakingmodel.PartyID, error)
Execute(ctx context.Context, input StartMatchmakingV2Input) (*matchmakingmodel.PartyID, error)
```

`RequestedAt` は handler が Start stream 開始時に 1 回だけ作り、polling 中も同じ値を使い回す。polling のたびに `time.Now()` を作り直すと、worker が作った party の `created_at` を追い越して見逃す可能性があるため禁止する。

### 5.2 Repository method を分ける

現在:

```go
FindActivePartyByUserID(ctx, userID)
```

変更案:

```go
FindActivePartyByUserIDSince(ctx, userID, since)
```

SQL 条件:

```sql
WHERE pm.user_id = $1
  AND p.status = 'active'
  AND p.created_at >= $2
ORDER BY p.created_at DESC, p.id DESC
LIMIT 1
```

既存の `FindActivePartyByUserID` は、他の用途があるなら残す。Start API の今回結果検知では使わない。

### 5.3 StartMatchmaking

`backend/src/usecase/start_matchmaking.go` は次の順にする。

1. `FindActivePartyByUserIDSince(input.UserID, input.RequestedAt)` を呼ぶ
2. 今回の Start 以降に作られた party があれば `party_id` を返す
3. なければ user の `match_making_status` を確認する
4. `none` なら `waiting` にする
5. `waiting` なら既存待機に attach する
6. `matched` は現状存在しない前提なので扱わない
7. `nil` を返し、handler 側の polling を継続する

重要なのは、過去 active party が存在しても 1 の時点で返さないこと。

### 5.4 StartMatchmakingV2

`backend/src/usecase/start_matchmaking_v2.go` も同じく、先頭の `FindActivePartyByUserID` を `FindActivePartyByUserIDSince` に置き換える。

その後、party が見つからない場合は `StartWaitingWithBuddyByUserID` を呼ぶ。buddy がある場合は従来通り buddy pair をまとめて `waiting` にする。

`StartWaitingWithBuddyByUserID` の SQL 条件は、現状の `match_making_status IN ('none', 'waiting')` のままでよい。現在の worker は `backend/docs/design-doc/matchmaking-status-reset-after-match.md` の方針どおり、マッチ成立ユーザーを `none` に戻し、不成立ユーザーを `waiting` に残す。そのため Start API の再実行で必要なのは「過去 active party を今回の結果として返さないこと」であり、`matched` を扱う条件追加ではない。

### 5.5 Handler

`backend/src/handler/matchmaking.go` で stream 開始時に `requestedAt` を作り、初回実行と polling の両方へ渡す。

疑似コード:

```go
requestedAt := time.Now()

partyID, err := h.startMatchmakingV2UseCase.Execute(ctx, usecase.StartMatchmakingV2Input{
	UserID: userID,
	RequestedAt: requestedAt,
})

...

partyID, err := h.startMatchmakingV2UseCase.Execute(ctx, usecase.StartMatchmakingV2Input{
	UserID: userID,
	RequestedAt: requestedAt,
})
```

`StartMatchmaking` も同じ形にする。

## 6. 採用しない案

### 6.1 Start 時に過去 party を archive する

過去 active party を `archive` に更新すれば Start API は古い party を返さなくなる。ただし、party に所属する他ユーザーから見た状態も同時に変わるため、1 人の再マッチ開始が他メンバーの active party を閉じる副作用を持つ。

chat 履歴の表示や `FindActiveByUserID` を使う interaction 側の意味も変わるため、今回の最小修正としては採用しない。

### 6.2 party_memberships を削除する

過去の membership を削除すると、chat / message 参照権限や参加者表示が壊れる。履歴を残す要件と相性が悪いため採用しない。

### 6.3 match attempt table を新設する

`match_attempts` や `match_entries` を導入すれば、Start API の 1 回ごとの attempt と結果 party を厳密に結びつけられる。ただし migration と worker の契約変更が大きくなる。

MVP の修正としては `requested_at` による検知範囲の限定を先に採用し、将来 queue / attempt の監査や retry 制御が必要になった段階で再検討する。

## 7. Failure mode

- Start API 呼び出し前から存在する active party は返さない
- Start API 呼び出し後に worker が作った active party は返す
- stream が途中で切れても、user が `waiting` になっていれば次回 Start で再度待機に attach できる
- 次回 Start の `requested_at` より前に作られた party は返さないため、切断直前に成立した party を次回 Start で復元できない可能性がある

最後のケースを避けたい場合は、mobile が Start stream 切断後に chat / party list を見る設計にするか、将来的に `match_attempts` で attempt と party を紐づける。

## 8. テスト観点

- 過去 active party が存在しても、Start usecase はその party を返さず waiting 開始へ進む
- `requested_at` 以降に作られた active party は Start usecase が返す
- handler polling 中は同じ `requested_at` を使い続ける
- `StartMatchmaking` と `StartMatchmakingV2` の両方で同じ挙動になる
- buddy ありの場合も、過去 active party ではなく新規 party の成立を待つ
- 複数 active party がある場合、`requested_at` 以降で最も新しい party を返す
- 過去 party の membership は削除されず、chat / message 参照権限を維持する

## 9. 今回やらないこと

- `mobile/` の画面状態修正
- `ml/` のマッチングロジック変更
- `party` lifecycle 全体の再設計
- 過去 party の archive / close 処理
- `match_attempts` table の追加
- public proto の変更
