# Load Testing Design Doc

- Status: Draft
- 関連 issue: none
- 対応する exec plan: [docs/exec-plans/active/2026-05-04-load-testing.md](/Users/s28022/src/github.com/CARookiesTraining2026/fresh26-team-k/docs/exec-plans/active/2026-05-04-load-testing.md)
- 実施 runbook: [docs/load-testing-runbook.md](/Users/s28022/src/github.com/CARookiesTraining2026/fresh26-team-k/docs/load-testing-runbook.md)
- 認証 bypass 設計: [docs/design-docs/load-testing-auth-bypass.md](/Users/s28022/src/github.com/CARookiesTraining2026/fresh26-team-k/docs/design-docs/load-testing-auth-bypass.md)
- 対象領域: `backend`, `ml`, `mobile`, `infra`
- 関連仕様:
  - [wiki/MatchMaking(MM).md](/Users/s28022/src/github.com/CARookiesTraining2026/fresh26-team-k/wiki/MatchMaking(MM).md)
  - [wiki/マッチメイキング仕様.md](/Users/s28022/src/github.com/CARookiesTraining2026/fresh26-team-k/wiki/マッチメイキング仕様.md)
  - [proto/public/matchmaking/v1/matchmaking.proto](/Users/s28022/src/github.com/CARookiesTraining2026/fresh26-team-k/proto/public/matchmaking/v1/matchmaking.proto)
  - [proto/public/interaction/v1/interaction.proto](/Users/s28022/src/github.com/CARookiesTraining2026/fresh26-team-k/proto/public/interaction/v1/interaction.proto)

## 1. 目的

Meshica を 8000 人規模の社内システムへ導入する前提で、ランチ時間帯の集中アクセスに対して backend API、stream subscribe、match worker、ML matching service、message API がどこまで耐えられるかを測定する。

この design doc は、初めて負荷試験を行う人が次を判断できる状態を正とする。

- 何を測るか
- どの順番で負荷を上げるか
- どの数値を合格 / 要調査とみなすか
- AWS 環境で安全に負荷生成するには何を準備するか
- 取得した結果をどう次の改善へつなげるか

## 2. 背景と想定トラフィック

導入先は 8000 人規模の会社である。利用想定は次の通り。

| 項目 | 想定 |
| --- | ---: |
| 月間利用者 | 10000 人 |
| 1 日あたり active user | 500 人 |
| ピーク時間帯 | 12:00 前後 |
| ピーク理由 | ランチに行きたい瞬間に match button を押し、即時 matching する |

MVP のマッチメイキングは「pool 人数が `min_party_size` 以上になった時点で即座に worker / ML により party を作る」前提である。したがって、平均負荷よりも、12:00 前後の短時間集中、stream の同時接続、match 成立通知の遅延、worker の 1 cycle 処理時間を重視する。

ピークモデルは 3 段階で扱う。

| モデル | 内容 | 目的 |
| --- | --- | --- |
| 基準ピーク | 500 active user のうち 20-40% が 5 分以内に match 操作 | 現実的な昼ピークを見る |
| 高負荷ピーク | 500 active user が 1-3 分以内に match 操作 | 設計余裕を見る |
| スパイク | 1 分間に 3000 start request | 異常集中時の劣化と保護動作を見る |

## 3. 対象 API / worker

### 3.1 Matchmaking

主対象は public matchmaking API と match worker である。

- `GetMyMatchmakingStatus`
- `StartMatchmaking`
- `StartMatchmakingV2`
- `CancelMatchmaking`
- `SubscribeMyMatchmakingStatus`
- `SubscribeWaitingUserCount`
- match worker
- backend から ML match-maker への internal gRPC call

`StartMatchmakingV2` は位置情報を持つため、現行 mobile 主経路であれば優先して測る。legacy の `StartMatchmaking` は互換性確認または残存利用がある場合に限って測る。

### 3.2 Chat / party

マッチ成立直後の導線として、interaction API も測る。

- `ListParties`
- `SendPartyMessage`
- `ListPartyMessages`
- `ListPartyParticipants`
- `SubscribeMyMessageEvents`

chat は match worker ほど瞬間負荷が大きくない想定だが、match 成立後に `ListParties` / `ListPartyMessages` / message subscribe が連続するため、matching scenario に含めて端から端まで観測する。

## 4. 測定指標

### 4.1 API latency

| 対象 | 指標 |
| --- | --- |
| `StartMatchmakingV2` | p50, p90, p95, p99, timeout rate |
| `CancelMatchmaking` | p50, p90, p95, p99 |
| `GetMyMatchmakingStatus` | p50, p90, p95, p99 |
| `ListParties` / `ListPartyMessages` | p50, p90, p95, p99 |
| `SendPartyMessage` | p50, p90, p95, p99, duplicated message rate |

streaming RPC は「initial response までの時間」と「stream 継続中の event 到達時間」を分けて測る。

### 4.2 Worker / ML latency

| 対象 | 指標 |
| --- | --- |
| match worker 1 cycle | cycle duration p50, p90, p95, p99 |
| waiting 人数別処理時間 | waiting users: 10, 50, 100, 300, 500, 1000, 3000 |
| ML call | request count, latency, error rate |
| DB 反映 | transaction latency, lock wait, rollback count |
| match 成立通知 | party 作成時刻から user stream event 到達まで |

worker は API RPS よりも「10 秒以内に何人分の waiting user を処理できるか」を主要指標にする。

### 4.3 Throughput / concurrency

| 対象 | 指標 |
| --- | --- |
| `StartMatchmakingV2` | RPS, concurrent users, saturation point |
| `SubscribeMyMatchmakingStatus` | concurrent streams, disconnect rate, reconnect rate |
| `SubscribeWaitingUserCount` | concurrent streams, update fan-out latency |
| `SubscribeMyMessageEvents` | concurrent streams, event delivery latency |
| match worker | parties / cycle, users / cycle, users processed within 10s |

### 4.4 Error / stability

- 5xx rate
- application error rate
- timeout rate
- stream disconnect rate
- worker panic / restart count
- ECS task restart count
- DB connection pool exhaustion
- DB CPU / memory / connection count
- ALB / ECS / Service Connect 5xx
- CloudWatch log error count

## 5. 試験シナリオ

負荷試験は、いきなり最大負荷をかけず、単体、結合、ピーク、スパイクの順で上げる。

### 5.1 Smoke

目的は負荷ツール、認証 token、endpoint、test user、監視 dashboard が正しく動くことの確認である。

- 10 users
- 1-2 分
- `GetMyMatchmakingStatus`
- `StartMatchmakingV2`
- `SubscribeMyMatchmakingStatus`
- `ListParties`
- `SendPartyMessage`

この段階で 5xx、認証失敗、stream が閉じない問題がある場合は、負荷を上げない。

### 5.2 Baseline

目的は無負荷に近い状態の基準値を作ることである。

- 50 users
- 5 分
- match start: 1-5 RPS
- subscribe: 50 concurrent streams
- message: 1-2 RPS

以降の結果は baseline との差分で評価する。

### 5.3 Lunch realistic peak

目的は 1 日 500 active user の昼ピークを再現することである。

- 500 active users
- 5 分 ramp-up
- 10 分 sustain
- 5 分 ramp-down
- 参加者の 20-40% が `StartMatchmakingV2`
- home 表示中の user は `SubscribeMyMatchmakingStatus` を維持
- waiting 画面の user は `SubscribeWaitingUserCount` も維持
- match 成立後に `ListParties`, `ListPartyParticipants`, `ListPartyMessages` を呼ぶ
- 一部 user が `SendPartyMessage` を送る

### 5.4 Lunch high peak

目的は想定より鋭いピークに対する余裕を見ることである。

- 500 users が 1-3 分以内に `StartMatchmakingV2`
- subscribe は 500 concurrent streams を維持
- worker が 10 秒以内に waiting user を処理できるかを見る

### 5.5 Spike

目的は異常集中時の劣化が制御されるかを見ることである。

- 1 分間に 3000 `StartMatchmakingV2`
- 3000 matching status streams
- 必要に応じて 3000 waiting count streams

このシナリオは staging / dev の capacity と cost 上限を確認してから実施する。production 相当データに対して実行しない。

### 5.6 Soak

目的は stream、connection pool、memory leak、worker の周期処理が長時間で劣化しないかを見ることである。

- 200-500 concurrent users
- 60-120 分
- subscribe stream を維持
- 低頻度で status / party / message API を呼ぶ

## 6. 試験環境

負荷生成元はローカル端末ではなく、会社 AWS account 内の public subnet に一時的な EC2 を立てて実行する。

理由:

- 会社 AWS 環境への大量通信がローカルや社外 IP からの攻撃的 traffic と判定される可能性を下げる
- network latency を AWS 内に寄せ、backend 側の処理能力を見やすくする
- security group / IAM / CloudWatch による統制をかけやすい

### 6.1 Load generator EC2

推奨初期構成:

| 項目 | 値 |
| --- | --- |
| subnet | public subnet |
| instance | `c7i.large` または同等以上から開始 |
| OS | Amazon Linux 2023 |
| inbound | SSM Session Manager 優先。SSH を開ける場合は固定 office IP のみ |
| outbound | target endpoint と必要な AWS API のみ |
| IAM | CloudWatch Logs / SSM / Secrets 参照など必要最小限 |
| lifecycle | 試験後に stop ではなく terminate |

EC2 は負荷試験専用とし、試験 run id、担当者、期限 tag を付ける。

### 6.2 Load tool

gRPC / streaming RPC を扱える tool を使う。

候補:

- `ghz`: unary / server streaming gRPC の負荷に使いやすい
- `k6`: HTTP / scenario orchestration / summary 出力に使いやすい。gRPC と streaming 対応は実装方式を確認する
- 独自 Go load client: Connect / gRPC の認証、stream 継続、mobile に近い user journey を再現しやすい

最初は `ghz` で API ごとの限界を測り、次に独自 Go load client または k6 で end-to-end user journey を測る方針を推奨する。

### 6.3 Test data

負荷試験用に専用 organization と test users を用意する。

- 実在 user を使わない
- token / session は試験用 user だけに限定する
- user 数は 500 / 1000 / 3000 の段階で作成できるようにする
- party / message / matchmaking state は run ごとに cleanup できるようにする
- test data は production user と同じ organization に混ぜない

## 7. 実施手順

初回の標準手順は次の通り。

1. 試験対象環境を決める。
   - 原則 dev / staging。
   - production に対する負荷試験は別途承認を必須にする。
2. 試験日時を決める。
   - 12:00 本番ピークと重ねず、まずは影響の少ない時間に行う。
3. stop condition を決める。
   - 5xx rate、DB CPU、task restart、cost、手動停止担当を事前に決める。
4. test user と token を準備する。
5. load generator EC2 を作る。
6. 負荷ツールを install し、smoke scenario を実行する。
7. CloudWatch / tracing / logs / DB metrics の dashboard を開く。
8. baseline を測る。
9. realistic peak を測る。
10. high peak を測る。
11. spike は承認後に実施する。
12. 試験後に EC2 と test data を削除する。
13. 結果を run ごとに docs または issue に残す。

## 8. 観測・ログ・メトリクス

最低限、次の粒度で metric / log を残す。

### 8.1 Request correlation

負荷ツールは run id と scenario name を request metadata に付与する。

例:

- `x-load-test-run-id`
- `x-load-test-scenario`
- `x-load-test-virtual-user-id`

backend log / trace で同じ値を追える状態にする。

### 8.2 Backend

- RPC name
- status code
- latency
- auth latency
- DB query latency
- DB connection acquisition latency
- stream open count
- stream close reason
- event fan-out latency

### 8.3 Worker

- cycle start / end
- waiting user count
- organization count
- party count
- unmatched count
- ML call latency
- DB apply latency
- cycle duration
- skipped / failed organization count

### 8.4 ML

- request count
- user count per request
- algorithm duration
- response party count
- error count
- container CPU / memory

### 8.5 DB / infra

- Aurora CPU / memory
- active connections
- lock wait
- slow queries
- ECS CPU / memory
- task restart
- ALB / Service Connect 4xx / 5xx
- network bytes

## 9. 判定基準

初期の合格基準は provisional とする。1 回目の baseline 結果を見て、現実的な SLO に更新する。

| 項目 | 初期基準 |
| --- | --- |
| `StartMatchmakingV2` p95 | 500ms 以下 |
| `StartMatchmakingV2` p99 | 1500ms 以下 |
| match 成立通知 p95 | 10s 以下 |
| worker cycle p95 | 10s 以下 |
| `SendPartyMessage` p95 | 500ms 以下 |
| stream disconnect rate | 1% 以下 |
| 5xx rate | 0.1% 以下 |
| timeout rate | 0.1% 以下 |
| ECS task restart | 0 |
| DB connection pool exhaustion | 0 |

spike scenario は「すべて成功」を合格基準にしない。rate limit、queueing、backpressure、degraded latency が観測でき、システムが復旧することを確認する。

## 10. リスクと安全対策

| リスク | 対策 |
| --- | --- |
| 実ユーザー影響 | dev / staging で開始し、production 実施は別承認にする |
| AWS cost 増加 | EC2 / ECS / DB の上限と実施時間を決める |
| WAF / security alert | AWS 内 EC2 から実行し、事前に担当者へ連絡する |
| DB 汚染 | 専用 organization / test users / cleanup を使う |
| token 漏洩 | Secrets Manager / SSM を使い、script に平文を書かない |
| 負荷ツール EC2 放置 | tag に期限を付け、試験後 terminate する |
| 本番相当 data 破壊 | destructive API や cleanup 対象を test organization に限定する |

## 11. 今回やらないこと

- production への無承認負荷試験
- 実 user account を使った負荷試験
- 外部 SaaS から会社 AWS endpoint へ直接大量 traffic を送ること
- 負荷試験結果だけを根拠に ML algorithm の品質を評価すること
- production autoscaling 設計の確定

## 12. 未確定事項

- 現行 AWS 構成の正式な環境名、VPC / subnet / security group。
- 認証 token を負荷試験用に一括発行する方法。
- 負荷ツールを `ghz`, `k6`, 独自 Go client のどれに寄せるか。
- `StartMatchmaking` と `StartMatchmakingV2` のどちらが現在の mobile 正経路か。
- stream RPC の event delivery latency を backend 側でどの timestamp 差分として記録するか。
- 500 active user のうち、実際に 12:00 付近で match button を押す割合。
- production 実施が必要になった場合の承認者と連絡手順。
