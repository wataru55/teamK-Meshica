# 2026-05-01 Matchmaking Organization Batching Plan

- Status: Active
- Design doc: `../../../backend/docs/design-doc/matchmaking-organization-batching.md`
- Target area: `backend`
- Related issue: none
- Owner: Codex

## 目的

match worker が organization を跨いだ waiting candidates をまとめて ML に渡してしまい、`user belongs to a different organization` で batch 全体が失敗する問題を根本対応する。

worker は organization ごとに候補を分割し、ML 呼び出しと DB 反映を organization batch 単位で実行する。

## 対象範囲

- `backend/src/domain/matchmaking/repository/`
  - waiting candidates を organization ごとに表現する model / interface を追加または拡張する。
- `backend/src/infrastructure/matchmaking/`
  - waiting candidates 取得時に `organization_id` を取得し、organization ごとに group 化する。
- `backend/src/usecase/run_matchmaking_worker.go`
  - organization batch ごとに ML 呼び出しと `ApplyMatchResult` を行う。
  - org 単位の log と failure isolation を追加する。
- backend tests
  - repository / usecase の unit test または integration 寄り test を追加する。

## スコープ外

- internal proto への `organization_id` 追加。
- ML 側 random algorithm の変更。
- mobile 側の変更。
- buddy relation の修復機能。
- legacy non-buddy path の削除。

## 前提

- party は単一 organization の user だけで構成する。
- buddy group は分割しない。
- buddy member は正常データでは同一 organization に属する。
- ML は organization を知らず、backend が単一 organization の candidates だけを request に入れる。
- `ApplyMatchResult` の organization invariant は defense-in-depth として残す。

## issue 対応範囲

親 issue は未紐付け。

今回の実装範囲は、ローカル検証で見つかった worker の organization 混在問題を backend 側で修正することに限定する。必要なら実装後に issue / PR へこの design doc を紐付ける。

## 担当

実装担当は Codex。

実装時は `backend/` 配下を主な編集範囲とし、共有 exec plan の進捗だけ `docs/exec-plans/active/` に記録する。

## 実施ステップ

1. `WaitingCandidates` 周辺の domain / repository model を確認し、organization batch を表現する型を追加する。
2. `PostgresMatchWorkerRepository.FindWaitingCandidates` を organization aware に変更する。
3. buddy group の organization 整合性を検証し、異常 group を ML request から除外または skip する。
4. `run_matchmaking_worker.executeBuddyBatch` を organization batch loop に変更する。
5. org 単位の log を追加する。
6. org 単位で失敗を集約し、成功済み org の commit を巻き戻さない error handling にする。
7. repository / usecase tests を追加する。
8. `go test ./src/domain/matchmaking/... ./src/usecase/... ./src/infrastructure/matchmaking/...` を実行する。

## 検証観点

- 同一 org の waiting user 4 人だけなら従来通り party が作られる。
- 異なる org の waiting user が混在しても、ML request は org ごとに分かれる。
- org A が min party size 未満でも、org B が min party size 以上なら org B は match できる。
- org A の `ApplyMatchResult` が失敗しても org B の DB 反映は commit 済みで残る。
- buddy pair は同じ org batch の `buddy_groups` として ML に渡る。
- buddy pair が別 org に割れている異常データは ML に渡らない。
- `enable_buddy_matching=true` の worker log に `organization_id` が出る。

## 未確定事項

- 異常 buddy group の扱いを「skip」だけにするか、member user の status を `waiting` のまま維持する明示処理を入れるか。
- legacy non-buddy path を今後削除するか、同様に organization batching 対応するか。
- org 単位で一部失敗した場合の worker process の最終 error を、監視上 error として返すか warn に留めるか。

## 進捗メモ

- 2026-05-01: Design doc 作成。実装方針は Codex が担当する。
- 2026-05-01: org batch 型、Postgres candidate 取得、worker の org 単位 ML 呼び出し / DB 反映、domain / usecase tests を実装。
- 2026-05-01: `go test ./...` で backend 全体のテスト通過を確認。
