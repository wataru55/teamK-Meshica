# CancelMatchmaking Stream Close Backend Design Doc

- Status: Draft
- Target area: `backend`
- Related APIs:
  - `StartMatchmaking`
  - `StartMatchmakingV2`
  - `CancelMatchmaking`
  - `GetMyMatchmakingStatus`
- Related code:
  - `backend/src/handler/matchmaking.go`
  - `backend/src/usecase/cancel_matchmaking.go`
  - `backend/src/usecase/start_matchmaking.go`
  - `backend/src/usecase/start_matchmaking_v2.go`
  - `backend/src/infrastructure/matchmaking/postgres_matchmaking_repository.go`

## 1. 目的

ユーザーがマッチング待機画面でキャンセルボタンを押したときに、backend 側で次の状態にする。

- `CancelMatchmaking` RPC が user の `match_making_status` を `waiting` から `none` に戻す
- 実行中の `StartMatchmaking` / `StartMatchmakingV2` stream が終了する
- cancel 後に同じ Start stream が user を再び `waiting` に戻さない

理想状態は「cancel RPC を叩くと Start の connection が閉じ、user status が `none` になる」である。

## 2. 調査結果

### 2.1 CancelMatchmaking usecase

`backend/src/usecase/cancel_matchmaking.go` は、現在すでに status 更新としては正しい挙動になっている。

```go
status, err := u.repository.GetMatchMakingStatusByUserID(ctx, userID)
...
if status.Value() != matchmakingmodel.MatchMakingStatusWaiting {
	return nil
}
...
return u.repository.UpdateMatchMakingStatusByUserID(ctx, userID, noneStatus)
```

つまり、backend 単体では `CancelMatchmaking` を叩いた後に `GetMyMatchmakingStatus` が `NONE` を返すかで、`waiting -> none` の更新を確認できる。

### 2.2 StartMatchmaking / StartMatchmakingV2 stream

`backend/src/handler/matchmaking.go` の Start stream は、現状では次のどちらかでしか終了しない。

- client 側が connection を切って `ctx.Done()` になる
- backend が party を見つけて `StartMatchmakingResponse{party_id}` を返す

cancel RPC が別 connection で呼ばれても、Start stream の `ctx` は自動では cancel されない。そのため、`CancelMatchmaking` だけでは Start stream は閉じない。

### 2.3 cancel 後に再 waiting へ戻る可能性

Start stream の polling では、ticker ごとに Start usecase を再実行している。

```go
case <-ticker.C:
	partyID, err := h.startMatchmakingUseCase.Execute(ctx, ...)
```

`StartMatchmakingV2` も同様に `startMatchmakingV2UseCase.Execute` を再実行する。

この usecase は「party が見つからなければ waiting を開始する」責務を持つ。そのため、cancel RPC が user status を `none` に戻しても、Start stream が生き続けていると次の polling で Start usecase が再実行され、再び `waiting` に戻す可能性がある。

これが「キャンセルボタンを押しても反応しない」ように見える主因である。

### 2.4 matchmaking-client で確認できること

`backend/src/cmd/matchmaking-client/main.go` は `cancel` RPC に対応している。

```bash
cd backend
go run ./src/cmd/matchmaking-client \
  --base-url http://localhost:8080 \
  --rpc cancel
```

ただし、この client は現在 `Authorization` header を付けない。認証が有効な環境では `Unauthenticated` になる可能性がある。

また、`cancel` は unary RPC なので、別 terminal で実行中の `start` stream を直接閉じる確認まではできない。現状確認できるのは、cancel RPC が成功するかと、その後の status が `NONE` になるかである。

## 3. 問題の定義

現在の実装では `CancelMatchmaking` の DB 更新と `StartMatchmaking` stream の lifecycle が連動していない。

必要なのは、Start stream 側が「自分が待機を開始した後に、その待機が cancel された」ことを検知して終了することである。

## 4. 結論

主な修正対象は `StartMatchmaking` / `StartMatchmakingV2` RPC 側である。

`CancelMatchmaking` RPC は、現状の責務どおり user status を `waiting` から `none` に戻す。Start stream の connection を直接破棄する責務は持たせない。

その代わり、Start stream 側の polling を修正し、cancel によって user status が `none` へ戻ったことを検知したら stream を正常終了する。

## 5. 現状の状態

現在の Start stream は、初回だけでなく polling のたびに Start usecase を再実行している。

```text
Start RPC begins
  -> Start usecase executes
  -> user becomes waiting
  -> no party yet
  -> keep stream open

polling tick
  -> Start usecase executes again
  -> if no party, user is still treated as matchmaking target
  -> keep stream open
```

この状態で別 connection から `CancelMatchmaking` を叩くと、DB 上は一度 `waiting -> none` になる。

```text
Cancel RPC
  -> status waiting
  -> update to none
```

しかし Start stream は別 connection なので `ctx.Done()` にはならない。さらに次の polling tick で Start usecase が再実行されるため、Start stream 側が user を再び `waiting` に戻す可能性がある。

```text
polling tick after cancel
  -> Start usecase executes again
  -> no party
  -> status none, so start waiting again
  -> stream remains open
```

その結果、mobile から見るとキャンセルボタンを押しても待機画面が閉じない、またはすぐ待機状態に戻るように見える。

## 6. 修正後の状態

修正後は、Start stream の責務を次の 2 段階に分ける。

### 6.1 初回だけ waiting を開始する

Start RPC 開始時にだけ Start usecase を呼ぶ。

```text
Start RPC begins
  -> Start usecase executes once
  -> user becomes waiting
  -> no party yet
  -> keep stream open
```

### 6.2 polling は read-only にする

polling では Start usecase を再実行しない。代わりに read-only な監視処理だけを行う。

```text
polling tick
  -> find party created after Start requestedAt
  -> if party exists, send party_id and close stream
  -> if no party, read user matchmaking status
  -> if status is waiting, continue stream
  -> if status is none, treat as canceled and close stream
```

cancel 後は次のようになる。

```text
Cancel RPC
  -> status waiting
  -> update to none

next Start polling tick
  -> no party
  -> read status none
  -> stream returns nil and closes
```

これにより、`CancelMatchmaking` は DB status 更新、`StartMatchmaking` / `StartMatchmakingV2` は stream lifecycle 管理、という責務分担になる。

## 7. 影響

### 7.1 StartMatchmaking / StartMatchmakingV2

影響あり。

- polling ごとに Start usecase を再実行しなくなる
- cancel 後に `none -> waiting` へ戻らなくなる
- cancel 検知時は response body を送らずに stream を正常終了する
- party 成立時は従来通り `StartMatchmakingResponse{party_id}` を 1 回返して stream を閉じる

### 7.2 CancelMatchmaking

影響は小さい。

- usecase の基本挙動は現状維持
- `waiting` の user を `none` に戻す
- Start stream の context / connection を直接操作しない

### 7.3 GetMyMatchmakingStatus / SubscribeMyMatchmakingStatus

直接の仕様変更はない。

- cancel 後は `GetMyMatchmakingStatus` が `NONE` を返す
- `SubscribeMyMatchmakingStatus` は status polling の既存挙動に従う

### 7.4 match worker

直接の変更は不要。

- worker は `waiting` user だけを候補にする
- cancel 後に status が `none` なら、その user は次回 worker の候補から外れる
- Start stream 側が再 waiting に戻さなくなることで、worker にキャンセル済み user が再投入されるのを防ぐ

### 7.5 buddy matchmaking

今回の修正では、buddy の同時 cancel 仕様は扱わない。

`StartMatchmakingV2` の初回実行では、従来通り `StartWaitingWithBuddyByUserID` によって buddy pair をまとめて `waiting` にする。polling を read-only に分ける修正も `StartMatchmakingV2` に適用するため、cancel 後に同じ stream が login user を再び `waiting` に戻す問題は防げる。

ただし、現状の `CancelMatchmaking` は login user 1 人の status だけを `waiting -> none` に戻す。buddy の相方も同時に `none` に戻すか、片方だけ cancel した場合に buddy pair をどう扱うかは未確定である。

このため、本 design doc の対象は「Start stream が cancel 後に再 waiting 化しないこと」と「login user の stream を閉じること」までとする。buddy pair 全体の cancel 挙動は別 task で設計する。

### 7.6 mobile

backend contract としては、cancel 後に Start stream が正常終了するようになる。

mobile は cancel RPC 成功、または Start stream 終了を受けて待機画面を閉じられる。response body なしの正常終了を cancel 完了として扱えるかは mobile 側で確認が必要。

### 7.7 認証と client

`backend/src/cmd/matchmaking-client` では `cancel` RPC の疎通確認はできる。ただし Authorization header を送らないため、認証が有効な環境では `Unauthenticated` になる可能性がある。

## 8. 採用案

Start stream の polling では、待機開始 usecase を毎回再実行しない。

初回だけ Start usecase で waiting を開始し、その後の polling は次の確認だけを行う。

1. 今回の Start 開始後に作られた party があるか
2. user の matchmaking status がまだ `waiting` か

polling 中に status が `none` になっていたら、cancel 済みとみなして stream を正常終了する。

これにより、cancel RPC が直接 Start stream の `context.CancelFunc` を持たなくても、最大 polling interval 後に Start stream を閉じられる。

## 9. 変更案

### 9.1 Repository / usecase に polling 用の read-only query を用意する

Start polling 用に、待機開始を伴わない query を使う。

候補:

```go
type WatchMatchmakingResultInput struct {
	UserID      matchmakingmodel.UserID
	RequestedAt time.Time
}

type WatchMatchmakingResultOutput struct {
	PartyID  *matchmakingmodel.PartyID
	Canceled bool
}
```

処理:

1. `FindActivePartyByUserIDSince(userID, requestedAt)` で今回 Start 後の party を探す
2. party があれば `PartyID` を返す
3. party がなければ `GetMatchMakingStatusByUserID(userID)` を読む
4. status が `waiting` 以外なら `Canceled=true` を返す
5. status が `waiting` なら継続

### 9.2 Handler の Start stream loop を分離する

現在のように polling ごとに Start usecase を呼ぶのではなく、初回だけ Start usecase を呼ぶ。

疑似コード:

```go
requestedAt := time.Now()

partyID, err := startUseCase.Execute(ctx, StartInput{
	UserID: userID,
	RequestedAt: requestedAt,
})
if partyID != nil {
	return stream.Send(newStartMatchmakingResponse(partyID))
}

for {
	select {
	case <-ctx.Done():
		return nil
	case <-ticker.C:
		result, err := watchUseCase.Execute(ctx, WatchInput{
			UserID: userID,
			RequestedAt: requestedAt,
		})
		if result.Canceled {
			return nil
		}
		if result.PartyID != nil {
			return stream.Send(newStartMatchmakingResponse(result.PartyID))
		}
	}
}
```

この形にすると、cancel 後に Start usecase が再実行されないため、`none -> waiting` に戻る問題も防げる。

### 9.3 CancelMatchmaking は status 更新責務に集中する

`CancelMatchmaking` は現状通り、DB 上の `waiting -> none` を行う。

Start stream の終了は、Start stream 側が status 変更を polling で検知して行う。

`CancelMatchmaking` に server-side connection registry を持たせる案もあるが、MVP では採用しない。理由は以下。

- API server が複数 instance になった場合、別 instance の Start stream を直接 cancel できない
- in-memory registry は process restart に弱い
- 現在の backend はすでに DB polling を採用しているため、status polling に寄せる方が構成に合う

## 10. Backend 単体確認手順

認証が無効または local で固定 user resolver を使っている前提。

### 10.1 status を確認

```bash
cd backend
go run ./src/cmd/matchmaking-client \
  --base-url http://localhost:8080 \
  --rpc get-status
```

期待:

- 待機前: `MATCHMAKING_STATUS_NONE`
- Start 後: `MATCHMAKING_STATUS_WAITING`
- Cancel 後: `MATCHMAKING_STATUS_NONE`

### 10.2 Start stream を開始

terminal 1:

```bash
cd backend
go run ./src/cmd/matchmaking-client \
  --base-url http://localhost:8080 \
  --rpc start
```

期待:

- party ができるまで stream が待機する

### 10.3 Cancel を実行

terminal 2:

```bash
cd backend
go run ./src/cmd/matchmaking-client \
  --base-url http://localhost:8080 \
  --rpc cancel
```

現状の期待:

- cancel RPC は成功する
- DB status は `none` に戻る
- ただし Start stream は自動では閉じない、または次回 polling で再 waiting に戻る可能性がある

修正後の期待:

- cancel RPC が成功する
- DB status は `none` に戻る
- terminal 1 の Start stream が最大 `matchmakingPollInterval` 後に閉じる

## 11. テスト観点

- `CancelMatchmakingUseCase` は waiting user を none に戻す
- `CancelMatchmakingUseCase` は none user では no-op
- Start stream の polling は waiting 開始 usecase を再実行しない
- polling 中に status が none になったら stream を正常終了する
- polling 中に Start 開始後の party ができたら従来通り `party_id` を返す
- cancel 後に status が再び waiting へ戻らない
- `StartMatchmaking` と `StartMatchmakingV2` の両方で同じ挙動になる

## 12. 今回やらないこと

- mobile 側のキャンセルボタン実装の修正
- buddy pair の同時 cancel 仕様の確定
- buddy の相方も `waiting -> none` に戻す実装
- 片方だけ cancel した buddy pair を worker がどう扱うかの設計
- public proto の変更
- server-side connection registry の追加
- Redis / PubSub / LISTEN NOTIFY の導入
- party / message / membership の削除や archive
