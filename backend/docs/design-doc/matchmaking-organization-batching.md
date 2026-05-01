# Matchmaking Organization Batching Backend Design Doc

- Status: Draft
- Related issue: none
- Target area: `backend`
- Exec plan: `../../../docs/exec-plans/active/2026-05-01-matchmaking-organization-batching.md`
- Related code:
  - `backend/src/cmd/match-worker/main.go`
  - `backend/src/usecase/run_matchmaking_worker.go`
  - `backend/src/domain/matchmaking/repository/match_worker_repository.go`
  - `backend/src/infrastructure/matchmaking/postgres_matchmaking_repository.go`
  - `backend/src/infrastructure/ml/client.go`

## 1. 目的

match worker が waiting user を organization 単位で分割して処理する。

現在の worker は全 organization の waiting user をまとめて ML に渡すため、ML が異なる organization の user を同じ party に入れ得る。DB 反映時には domain model が party 内の organization 一致を検証するため、異なる organization が混ざると `user belongs to a different organization` で `ApplyMatchResult` が失敗する。

この design doc では、backend worker の候補取得、ML 呼び出し、DB 反映の単位を organization ごとに分けることで、別 organization の user が混ざっても他 organization の match 成立を阻害しない状態を正とする。

## 2. 問題の定義

### 現状の問題

- `FindWaitingCandidates` は `users` 全体から `match_making_status = 'waiting'` を取得している。
- ML には `user_ids` と `buddy_groups` だけを渡しており、`organization_id` は渡していない。
- ML の random algorithm は organization を知らないため、異なる organization の user を同じ party に入れる可能性がある。
- `Party.AddUser` は party 内 user の organization が異なる場合に `ErrUserFromDifferentOrganization` を返す。
- `ApplyMatchResult` は transaction 内で全 party を反映するため、1 party の検証失敗で batch 全体が rollback される。

### 期待する状態

- worker は waiting candidates を organization ごとに分ける。
- ML は 1 回の request につき単一 organization の candidates だけを受け取る。
- `ApplyMatchResult` も organization ごとの結果だけを受け取る。
- ある organization の処理が失敗しても、他 organization の処理は巻き戻されない。
- buddy group は同一 organization 内の atom として扱われ、buddy の非分割要件を維持する。

## 3. 現状の処理フロー

buddy matching 有効時の worker は以下の流れで動く。

1. `FindWaitingCandidates` で active かつ waiting の user を全件取得する。
2. `buddy_memberships` を left join して、single user と buddy group を組み立てる。
3. `CreateMatchesWithBuddyGroups` で ML に candidates を渡す。
4. ML が party と unmatched を返す。
5. `ApplyMatchResult` が party / party_memberships を作成し、成立 user の status を `none` に戻す。

このうち 1 から 4 が organization を意識していない。

## 4. 仕様

### 4.1 organization ごとの batch

worker は waiting candidates を `organization_id` ごとの batch に分割する。

```text
org A:
  user_ids: [...]
  buddy_groups: [...]

org B:
  user_ids: [...]
  buddy_groups: [...]
```

各 organization batch は独立して次を実行する。

1. participant count が `min_party_size` 未満なら skip する。
2. ML に `user_ids` と `buddy_groups` を渡す。
3. ML の結果を `ApplyMatchResult` で DB に反映する。
4. 成功 / 失敗を organization id とともに log に残す。

### 4.2 buddy group

buddy group は group 全体を同じ organization batch に入れる。

正常データでは、buddy member は同一 organization に属する前提とする。もし DB に異常データがあり、同一 buddy_id に複数 organization の user が含まれる場合、その buddy group は ML に渡さず unmatched 扱いまたは skip 扱いにし、明示 log を残す。

MVP 実装では、異常 buddy group の user を party に入れないことを優先する。異常 buddy group を自動修復したり、buddy relation を削除したりしない。

### 4.3 unmatched

ML が返す `unmatched_user_ids` は、同じ organization batch 内の user のみを含む想定で扱う。

ML が返す `unmatched_buddy_ids` は現時点の `ApplyMatchResult` に渡していない。buddy algorithm は buddy member を `unmatched_user_ids` に入れず、buddy_id として返すため、backend は unmatched buddy の member status を waiting に維持する。これは既存挙動を維持する。

### 4.4 failure isolation

organization A の ML 呼び出しまたは DB 反映が失敗しても、organization B の処理を中断しない。

worker の `Execute` は全 organization batch を試行し、失敗した organization が 1 つ以上あれば最後に error を返して log / metrics で検知できるようにする。ただし成功した organization の DB 反映は commit 済みとして残す。

## 5. ドメイン境界

organization 境界は backend の業務ルールであり、ML に判断させない。

- backend:
  - waiting candidates の organization 分割
  - buddy group の organization 整合性確認
  - party 作成時の organization invariant
  - DB 反映 transaction
- ML:
  - 渡された candidates 内での random grouping
  - buddy group 非分割
  - party size 制約

ML の request に `organization_id` を追加する必要はない。backend が organization ごとに request を分割すれば、既存 internal proto のまま invariant を守れる。

## 6. backend / ml 契約

既存の internal proto 契約を維持する。

```proto
message CreateMatchesRequest {
  repeated string user_ids = 1;
  repeated BuddyGroup buddy_groups = 2;
}
```

backend は 1 request に単一 organization の candidates だけを入れる。ML は request 内の candidates が同一 organization であることを前提にしてよい。

この前提は proto schema では表現されないため、backend design doc と tests で担保する。

## 7. 実装方針

### 7.1 repository model

`WaitingCandidates` を organization ごとに扱える形へ拡張する。

候補案:

```go
type OrganizationWaitingCandidates struct {
    OrganizationID string
    Candidates     WaitingCandidates
}
```

または `map[string]WaitingCandidates` を repository から返す。

`FindWaitingCandidates` は `organization_id` も取得し、rows を organization ごとに group by する。single user はその user の organization batch に入れる。buddy member は buddy_id ごとに集約し、同一 buddy_id 内の organization が 1 つならその organization batch の buddy group に入れる。

### 7.2 usecase

`executeBuddyBatch` は organization batch の list を受け取り、各 batch を独立して処理する。

```text
for each organization batch:
  if participant_count < min_party_size:
    continue
  call CreateMatchesWithBuddyGroups
  call ApplyMatchResult
```

log には少なくとも次を含める。

- `organization_id`
- `user_count`
- `buddy_group_count`
- `participant_count`
- `parties_user_ids`
- `unmatched_user_ids`
- `unmatched_buddy_ids`

### 7.3 ApplyMatchResult

`ApplyMatchResult` は既存の organization invariant を維持する。worker が organization ごとに分割しても、DB 反映時の defense-in-depth として `Party.AddUser` の検証は残す。

必要なら error message に organization batch の context を付与するのは usecase 側で行う。

### 7.4 legacy non-buddy path

`enable_buddy_matching = true` を現行の正とする。non-buddy path は残っているが、MVP の StartMatchmakingV2 / buddy-aware worker の主経路ではない。

non-buddy path でも同じ organization 問題は起こり得るため、後続で legacy path を削除するか、同様に organization 分割するかを検討する。今回の最小対応では buddy-aware path を優先する。

## 8. failure mode

| 条件 | 期待挙動 |
| --- | --- |
| ある org の participant count が min 未満 | その org は skip し、waiting を維持する |
| ある org の ML 呼び出しが失敗 | その org は未反映。他 org の処理は継続する |
| ある org の ApplyMatchResult が失敗 | その org の transaction は rollback。他 org の処理は継続する |
| buddy_id に複数 org の member がいる | その buddy group は match 対象外にし、log に出す |
| ML が別 org user を返す | backend 側の分割と input validation の不備なので `ApplyMatchResult` が最後の防衛線として失敗する |

## 9. テスト観点

- `FindWaitingCandidates` が organization ごとに candidates を分割する。
- single user は自分の organization batch に入る。
- buddy group は同じ organization batch に入る。
- 別 organization の waiting user が混在しても、ML request は organization ごとに分かれる。
- organization A が min party size 未満でも、organization B は match できる。
- organization A の `ApplyMatchResult` が失敗しても、organization B の成功は commit される。
- buddy group の member が別 organization に割れている異常データは ML に渡さない。
- `Party.AddUser` の organization invariant は残る。

## 10. 今回やらないこと

- internal proto に `organization_id` を追加すること。
- ML algorithm に organization 判定を追加すること。
- buddy relation の自動修復。
- organization を跨いだ match を許可すること。
- legacy non-buddy path の全面削除。
- mobile 側の API / UI 変更。
