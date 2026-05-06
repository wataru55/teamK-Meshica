# Matchmaking Status Reset After Match Backend Design Doc

- Status: Draft
- Related issue: none
- Target area: `backend`
- Related code:
  - `backend/src/cmd/match-worker/main.go`
  - `backend/src/usecase/run_matchmaking_worker.go`
  - `backend/src/infrastructure/matchmaking/postgres_matchmaking_repository.go`
  - `backend/src/usecase/start_matchmaking_v2.go`
  - `backend/src/handler/matchmaking.go`

## 1. 目的

マッチング成立後の user matchmaking status を `matched` ではなく `none` に戻す。

DB schema には引き続き `matched` が許可値として残っているが、今後の backend ロジックでは user の matchmaking status は実質的に `none` と `waiting` だけを扱う。マッチ成立そのものは `party` / `party_memberships` の存在で表現し、user status には保持しない。

## 2. 仕様変更

### 変更前

- user の `match_making_status` は `none -> waiting -> matched` を取り得る
- match worker が party 作成後、成立ユーザーの `match_making_status` を `matched` に更新する
- public proto には `MATCHMAKING_STATUS_MATCHED` がなく、backend は DB の `matched` を `MATCHMAKING_STATUS_NONE` に写像している

### 変更後

- user の runtime status は `none -> waiting -> none` とする
- match worker は party / party_memberships を作成した後、成立ユーザーの `match_making_status` を `none` に戻す
- match worker は成立ユーザーが所属していた buddy も同じ transaction 内で削除し、成立後は buddy 関係を持ち越さない
- active party の検知は `users.match_making_status` ではなく、既存通り `FindActivePartyByUserID` で行う
- DB check constraint と domain value object には `matched` を残してよいが、新規処理では `matched` を書き込まない

## 3. 現在の状態

### StartMatchmakingV2

`StartMatchmakingV2` は `backend/src/handler/matchmaking.go` で server stream として実装されている。

1. handler が login user を解決する
2. `StartMatchmakingV2UseCase.Execute` を呼ぶ
3. usecase は `FindActivePartyByUserID` で active party を先に確認する
4. active party がなければ `StartWaitingWithBuddyByUserID` で本人または buddy pair を `waiting` にする
5. handler は polling し、active party が見つかったら `StartMatchmakingResponse{party_id}` を返して stream を閉じる

重要なのは、マッチ成立検知が user status の `matched` ではなく active party の存在で行われている点である。したがって成立時に user status を `none` に戻しても、`StartMatchmakingV2` の返却条件は壊れない。

### match worker

`backend/src/cmd/match-worker/main.go` は `RunMatchmakingWorkerUseCase` を起動するだけで、実際の batch 処理は `backend/src/usecase/run_matchmaking_worker.go` にある。

- buddy 無効時:
  - `FindWaitingUserIDs` で `waiting` user を集める
  - ML の `CreateMatches` を呼ぶ
  - `ApplyMatchResult` で結果を DB に反映する
- buddy 有効時:
  - `FindWaitingCandidates` で single user と buddy group を集める
  - ML の `CreateMatchesWithBuddyGroups` を呼ぶ
  - `ApplyMatchResult` で結果を DB に反映する

`ApplyMatchResult` は現在、party と party_memberships を作った後に、成立ユーザーを `matched` に更新している。

```go
matchedStatus, err := matchmakingmodel.NewMatchMakingStatus(matchmakingmodel.MatchMakingStatusMatched)
...
user.ChangeMatchMakingStatus(matchedStatus)
...
UPDATE users
SET match_making_status = $2
WHERE id = ANY($1)
```

ここが今回の主な修正対象である。

### status API

`GetMyMatchmakingStatusUseCase` は DB の `matched` を public API 上では `MATCHMAKING_STATUS_NONE` として返している。

public proto `proto/public/matchmaking/v1/matchmaking.proto` は `NONE` と `WAITING` だけを公開しており、すでに新仕様に近い contract になっている。

### 既存 docs との関係

`backend/docs/start-matchmaking-realistic-plan.md` は「wiki の状態遷移は `waiting / - -> none / active` であり、MVP backend でもこの形を正とする」と記載している。一方で同じ文書の必要タスクには「一旦 matched のままの想定」と残っており、現実装もその暫定状態を反映している。

今回の design doc では、暫定状態を解消し、`waiting -> none + active party` を backend の正とする。

## 4. 影響範囲

### 直接影響

- `backend/src/infrastructure/matchmaking/postgres_matchmaking_repository.go`
  - `PostgresMatchWorkerRepository.ApplyMatchResult` が成立ユーザーへ書き込む status を `matched` から `none` に変える
  - 成立ユーザーが所属する `buddies` を削除し、`buddy_memberships` は FK cascade で削除する
  - 成立ユーザーの `buddy_status_failures` を削除し、成立後に古い buddy failure を表示しない
  - `matchedStatus` 変数と `user.ChangeMatchMakingStatus(matchedStatus)` は不要になる
  - unmatched user は引き続き `waiting` に残す
- `backend/src/domain/matchmaking/repository/match_worker_repository.go`
  - interface 変更は不要
  - `ApplyMatchResult` の意味を「party 作成 + 成立ユーザーを waiting から none に戻す」として扱う

### 間接影響

- `backend/src/usecase/run_matchmaking_worker.go`
  - 呼び出し方は変えない
  - `ApplyMatchResult` の post-condition が変わるため、worker usecase のテストを追加するなら期待値は `none` にする
- `backend/src/usecase/start_matchmaking_v2.go`
  - active party の有無で成立済みを返す既存設計を維持する
  - user status が `none` に戻っても、active party があれば waiting へ戻さない
- `backend/src/handler/matchmaking.go`
  - stream polling の成立条件は active party のままでよい
- `backend/src/usecase/get_my_matchmaking_status.go`
  - `matched` を `NONE` に写像する fallback は、既存 DB データや seed を読むため当面残してよい
- `backend/src/usecase/cancel_matchmaking.go`
  - cancel は `waiting` のみ `none` に戻す現状を維持する
  - `matched` no-op のテストは legacy status の許容として残すか、テスト名を legacy 意図に寄せる
- `backend/src/domain/matchmaking/model/match_making_status.go`
  - `MatchMakingStatusMatched` は DB 互換のため残してよい
  - 新規 write path では使わない

### DB / seed

- `backend/migrations/20260416234206-create-users.sql`
  - `CHECK (match_making_status IN ('none', 'waiting', 'matched'))` は変更しない
  - 既存 DB に `matched` がある可能性を考慮し、schema からはまだ消さない
- `backend/seeder/20260416234213-seed-initial-data.sql`
  - seed に `matched` が含まれている
  - 今回の最小修正では変更必須ではないが、手動確認データとして `matched` に依存しているなら新仕様とのズレを別 task で整理する

### mobile / proto

- public proto 変更は不要
- mobile は引き続き `NONE` / `WAITING` だけを見る
- マッチ成立後の結果取得は `StartMatchmakingV2` stream の `party_id` と active party / party_memberships に依存する

## 5. 直すべき場所

### 必須

1. `backend/src/infrastructure/matchmaking/postgres_matchmaking_repository.go`
   - `ApplyMatchResult` の成立ユーザー更新先を `MatchMakingStatusNone` に変更する
   - `matchedStatus` 生成を削除または `noneStatus` に置き換える
   - `user.ChangeMatchMakingStatus(...)` は `noneStatus` にするか、DB update だけに寄せる

2. `backend/src/infrastructure/matchmaking/*_test.go` または新規 repository test
   - `ApplyMatchResult` が party / party_memberships を作成すること
   - matched party に含まれる user の `match_making_status` が `none` になること
   - `unmatched_user_ids` は `waiting` のまま残ること

3. `backend/src/usecase/run_matchmaking_worker_test.go` を追加する場合
   - usecase は repository に結果を渡すだけなので、repository 側で十分に検証できるなら必須ではない
   - worker の責務は `ApplyMatchResult` の呼び出しまでであり、status の具体値は repository test に寄せる

### 任意

1. `backend/src/domain/matchmaking/model/models_test.go`
   - `MatchMakingStatusMatched` の validity test は残す
   - `TestUserChangeMatchMakingStatus` が `matched` への変更だけを例示しているため、`none -> waiting` または `waiting -> none` の例に変えると新仕様に沿う

2. `backend/src/usecase/cancel_matchmaking_test.go`
   - `matched user` の no-op test は legacy DB value の扱いとして残す
   - 新仕様の説明に合わせるならテスト名を `does nothing for non-waiting user` に寄せる

3. `backend/docs/start-matchmaking-realistic-plan.md`
   - 「一旦 matched のままの想定」という古い記述を obsolete にするか、本 design doc への参照に置き換える

## 6. 実装方針

`ApplyMatchResult` の transaction 内で、party 作成と membership 作成を終えた成立ユーザーに対して `match_making_status = 'none'` を書き込む。

成立状態の source of truth は次の組み合わせとする。

- `parties.status = 'active'`
- `party_memberships` に user が所属している

user の `match_making_status` は「現在 matchmaking queue に入っているか」だけを示す。

| 状態 | user.match_making_status | party / membership |
| --- | --- | --- |
| 未参加 | `none` | active party なし |
| 待機中 | `waiting` | active party なし |
| 成立済み | `none` | active party あり |
| 不成立で継続待機 | `waiting` | active party なし |

## 7. failure mode

- ML 呼び出し失敗時は現状通り `ApplyMatchResult` を呼ばないため、waiting は継続する
- `ApplyMatchResult` 中の party / membership / user update のいずれかが失敗した場合は transaction rollback する
- rollback 後は成立ユーザーだけが `none` になり、party が存在しない、という中途半端な状態を作らない
- legacy `matched` user が既存 DB に残っていても、`GetMyMatchmakingStatus` は `NONE` として返す

## 8. テスト観点

- matched party の user が `matched` ではなく `none` へ更新される
- party と party_memberships は従来通り作成される
- unmatched user は `waiting` のまま維持される
- `StartMatchmakingV2` は user status が `none` に戻った後も active party を見つけて `party_id` を返す
- DB に legacy `matched` が存在しても `GetMyMatchmakingStatus` は `NONE` を返す
- migration の check constraint は `matched` を許可したままでも新規 write path が `matched` を使わない

## 9. 今回やらないこと

- DB schema から `matched` を削除すること
- public proto に `matched` を追加すること
- mobile 側の状態 enum を増やすこと
- party lifecycle や chat room 作成責務の変更
- 既存 seed の全面整理
