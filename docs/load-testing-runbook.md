# Load Testing Runbook

- Status: Draft
- 対応する design doc: [docs/design-docs/load-testing.md](/Users/s28022/src/github.com/CARookiesTraining2026/fresh26-team-k/docs/design-docs/load-testing.md)
- 認証 bypass 設計: [docs/design-docs/load-testing-auth-bypass.md](/Users/s28022/src/github.com/CARookiesTraining2026/fresh26-team-k/docs/design-docs/load-testing-auth-bypass.md)
- 対応する exec plan: [docs/exec-plans/active/2026-05-04-load-testing.md](/Users/s28022/src/github.com/CARookiesTraining2026/fresh26-team-k/docs/exec-plans/active/2026-05-04-load-testing.md)
- 対象読者: 初めて Meshica の負荷試験を実施する人

## 1. この doc の目的

この doc は、負荷試験の実施方法を具体化する runbook である。

特に次の疑問に答える。

- 負荷試験用 EC2 はどれくらいの性能が必要か。
- 500 人利用を再現するとき、500 user account が必要か。
- 1 user が 500 request すれば 500 人相当とみなせるか。
- 初回はどの順番で、何を準備し、何を見ればよいか。

設計上の測定指標や合格基準は design doc を正とする。この runbook は、実際に手を動かすための手順に寄せる。

## 2. 結論

### 2.1 EC2 は最初から巨大でなくてよい

初回は `c7i.large` または同等の 2 vCPU / 4 GiB 程度から始めてよい。

ただし、負荷生成 EC2 が先に詰まると backend の限界ではなく「負荷ツールの限界」を測ってしまう。そのため、負荷試験中は target 側だけでなく load generator 側の CPU、memory、network、open files、connection error も見る。

目安:

| 試験 | load generator |
| --- | --- |
| smoke / baseline | `c7i.large` 1 台で十分 |
| 500 concurrent streams | `c7i.large` 1 台から開始し、CPU 60% 超または client error が出たら増強 |
| 3000 spike | `c7i.xlarge` 以上、または複数 EC2 に分散 |

重要なのは instance type の名前ではなく、負荷生成側が bottleneck になっていないことを確認することである。

### 2.2 500 人シナリオは原則 500 user account を使う

マッチング負荷試験では、原則として 500 個の test user account を用意する。

理由:

- `StartMatchmakingV2` は user の matchmaking status を更新するため、同じ user で 500 回叩いても 500 人が waiting になるわけではない。
- `SubscribeMyMatchmakingStatus` は user ごとの状態 stream なので、同じ user 500 stream では fan-out や state 分散が現実とずれる。
- worker は waiting user 数、party 作成数、DB 更新数に依存するため、distinct user 数が重要。
- chat / party API も party membership に依存するため、1 user 連打では実際の party 分散を再現できない。

1 user が 500 request する方法は、認証や stateless な read API の単純な限界測定には使える。ただし、matching / status / stream / party / message の end-to-end 負荷試験では使わない。

### 2.3 PERMAN 認証は負荷試験では通さない

PERMAN 認証では実在する社内メールアドレスが必要なため、500 / 3000 test users を PERMAN 経由で作ることはしない。

負荷試験では、別途 load-test Go API ECS service を立て、その service だけ `AUTH_API_AUTH_PROVIDER=stub` にする。load generator は `Authorization: Bearer <test-user-id>` を付けて RPC を叩く。

```text
load generator EC2
  -> load-test Go API service
     AUTH_API_AUTH_PROVIDER=stub
  -> Aurora

match-worker
  -> Aurora
  -> python ML service
```

通常 Go API service は `cognito` のまま触らない。

## 2.4 あなたがやる手順

初回の作業順はこれでよい。

1. infra に load-test Go API ECS service を追加する。
   - 既存 Go API と同じ image を使う。
   - env は `AUTH_API_AUTH_PROVIDER=stub` にする。
   - normal Go API service は変更しない。
   - Terraform の既定 desired count は `0`。試験時だけ `1` に上げる。
2. load-test service の到達経路を作る。
   - internal ALB を使い、public internet に出さない。
   - load generator EC2 からだけ叩けるようにする。
3. 必要なら GitHub Actions を更新する。
   - 既存 image を使うだけなら image push は不要。
   - code 変更がある場合だけ Go image を push する。
   - `deploy_go_loadtest=true` で load-test Go API service に反映する。
   - 起動する場合は `loadtest_desired_count=1` にする。
4. DB に load test 専用 organization / users を seed する。
   - 500 / 1000 / 3000 users。
   - `users.id` を bearer token として使う。
5. load generator EC2 を作る。
   - Terraform output の `loadtest_generator_security_group_id` を EC2 に付ける。
   - Terraform output の `loadtest_api_internal_url` を endpoint にする。
6. smoke する。
   - `Authorization: Bearer <test-user-id>` で `GetMyMatchmakingStatus` が通ること。
   - `StartMatchmakingV2` が unauthenticated にならないこと。
   - worker が waiting users を拾い、Python ML service まで流れること。
7. 10 / 50 / 500 / 3000 の順に負荷を上げる。
8. 試験後に load-test service を止め、test data と EC2 を cleanup する。

## 3. user 数と request 数の考え方

負荷試験では、次を分けて考える。

| 概念 | 意味 | Meshica での例 |
| --- | --- | --- |
| users | distinct な test user account 数 | 500 人分の user id |
| virtual users | 負荷ツール上の並列実行単位 | 500 goroutines / VUs |
| requests | API 呼び出し回数 | `StartMatchmakingV2` 500 回 |
| streams | 開きっぱなしの server streaming connection | `SubscribeMyMatchmakingStatus` 500 本 |

「500 人が home を開いている」は、500 test users が 500 本の status stream を維持している状態に近い。

「500 人が match button を押す」は、500 distinct users がそれぞれ 1 回 `StartMatchmakingV2` を呼ぶ状態に近い。

「1 人が 500 回 match button を押す」は、repeat / idempotency / rate limit の試験であり、500 人利用の再現ではない。

## 4. 初回に用意するもの

### 4.1 Test data

最低限、次を用意する。

- load test 専用 organization
- 500 test users
- 1000 test users
- 3000 test users
- 各 test user の認証 token または session
- run 後に matchmaking status / party / message を cleanup する手段

最初から 3000 users を使わず、500 users で end-to-end が通ることを確認してから増やす。

### 4.2 Token file

負荷ツールは user ごとの token を読む。

例:

```json
[
  {
    "user_id": "load-user-0001",
    "authorization": "Bearer ..."
  },
  {
    "user_id": "load-user-0002",
    "authorization": "Bearer ..."
  }
]
```

この file は commit しない。EC2 上の一時 file、SSM Parameter Store、Secrets Manager のいずれかで扱う。

### 4.3 Run id

試験ごとに run id を決める。

例:

```text
loadtest-20260504-1200-baseline
```

request metadata、tool output、CloudWatch log 検索、結果メモに同じ run id を入れる。

## 5. Load generator EC2 の決め方

### 5.1 最初の推奨

初回は次でよい。

| 項目 | 値 |
| --- | --- |
| instance type | `c7i.large` |
| OS | Amazon Linux 2023 |
| network | public subnet |
| access | SSM Session Manager |
| lifecycle | 試験後 terminate |

500 concurrent streams で EC2 側が詰まる場合は、`c7i.xlarge` へ上げるか、2 台に分散する。

### 5.2 EC2 が bottleneck かどうかの見方

負荷試験中に EC2 上で見るもの:

```bash
top
free -m
ss -s
ulimit -n
```

目安:

| 状態 | 判断 |
| --- | --- |
| CPU が 80-90% に張り付く | load generator が詰まっている可能性が高い |
| memory が枯れる | instance size または tool の実装を見直す |
| open files が上限に近い | `ulimit -n` と systemd limit を見直す |
| client timeout が増えるが backend metrics は余裕 | network / load generator 側を疑う |
| EC2 は余裕、backend CPU / DB connection が詰まる | target 側の bottleneck として扱う |

### 5.3 3000 spike の考え方

3000 spike は 1 台 EC2 にこだわらない。

例:

- EC2 3 台
- 各 EC2 が 1000 users / 1000 streams を担当
- 同じ run id を使う
- user token file は重複しないように分割する

複数台に分けると、load generator の CPU / network 上限に引っ張られにくくなる。

## 6. 500 user scenario の作り方

### 6.1 役割分担

500 users 全員が同じことを同時にする必要はない。実際の使い方に近づけるため、役割を分ける。

例:

| group | 人数 | 動き |
| --- | ---: | --- |
| home viewers | 300 | `SubscribeMyMatchmakingStatus` を開いたままにする |
| match starters | 200 | `StartMatchmakingV2` を 5 分以内に 1 回呼ぶ |
| waiting viewers | match starters の一部 | `SubscribeWaitingUserCount` も開く |
| chat users | match 成立後の一部 | `ListParties` / `SendPartyMessage` を呼ぶ |

高負荷ピークでは、500 users 全員を match starters にして 1-3 分以内に start させる。

### 6.2 なぜ user を分けるか

user を分けることで、次が現実に近くなる。

- user ごとの matchmaking status update
- waiting pool の人数
- worker が処理する user 数
- party / party_membership の作成数
- stream event の配送先数
- chat room の分散

同じ user の連打では、これらがほぼ再現できない。

## 7. Tool の使い分け

### 7.1 ghz

`ghz` は API 単体の latency / RPS 測定に向いている。

使う場面:

- `GetMyMatchmakingStatus` の単純な latency
- `StartMatchmakingV2` の API 単体 latency
- unary gRPC の限界把握

注意:

- streaming RPC と mobile に近い user journey は表現しづらい。
- user ごとの token ローテーションや match 後の chat 導線は独自 client の方が扱いやすい。

### 7.2 独自 Go load client

Meshica の本命は独自 Go load client が向いている。

理由:

- public proto / generated client を使える
- user ごとの token を扱いやすい
- server streaming RPC を保持しやすい
- `StartMatchmakingV2` 後に stream event を待ち、`ListParties` / chat へ進む flow を書ける
- run id や virtual user id を metadata に入れやすい

初回実施では、まず小さい独自 client を作るのがよい。

### 7.3 k6

k6 は report / scenario 管理が強い。HTTP endpoint や simple gRPC には便利だが、今回の server streaming と mobile journey をどこまで自然に書けるかは事前確認が必要。

## 8. 初回の具体的な実施順

### Step 0: 実施前確認

次が未確定なら試験を始めない。

- 対象環境
- endpoint
- test organization
- test users
- token 準備方法
- cleanup 方法
- 手動停止担当
- 許容する最大負荷
- 実施時間帯

### Step 1: 10 users smoke

目的は疎通確認であり、性能評価ではない。

実施内容:

- 10 users が `SubscribeMyMatchmakingStatus` を開く
- 10 users が `GetMyMatchmakingStatus` を呼ぶ
- 3-10 users が `StartMatchmakingV2` を呼ぶ
- match 成立後に `ListParties` を呼ぶ

合格:

- auth が通る
- stream が開く
- start が成功する
- worker が動く
- party が作られる
- log / metrics で run id を追える

### Step 2: 50 users baseline

目的は通常時の基準値を作ること。

実施内容:

- 50 users
- 50 status streams
- 10-20 users が 5 分内に start
- 一部が chat API を呼ぶ

見るもの:

- API p50 / p95 / p99
- worker cycle duration
- stream disconnect
- DB connection
- ECS CPU / memory

### Step 3: 500 users realistic peak

目的は現実的な昼ピークを見ること。

実施内容:

- 500 users
- 300-500 status streams
- 100-200 users が 5 分内に start
- waiting users は waiting count stream を開く
- match 後に party / message API を呼ぶ

見るもの:

- `StartMatchmakingV2` p95 / p99
- match 成立通知 p95
- worker が 10 秒以内に処理できるか
- stream disconnect rate
- 5xx / timeout
- DB connection pool

### Step 4: 500 users high peak

目的は 500 人が短時間に集中したときの余裕を見ること。

実施内容:

- 500 users
- 500 status streams
- 500 users が 1-3 分内に start

見るもの:

- API saturation point
- worker cycle duration
- ML call latency
- DB lock / connection
- task restart

### Step 5: 3000 spike

目的は異常集中時の壊れ方と復旧を見ること。

実施条件:

- smoke / baseline / 500 peak が完了している
- 実施承認がある
- cost と停止条件が決まっている
- 必要なら load generator を複数台に分ける

実施内容:

- 3000 test users
- 1 分以内に `StartMatchmakingV2`
- 必要に応じて 3000 status streams

合格の考え方:

- すべてが高速成功する必要はない
- 5xx / timeout / rate limit / queueing が観測できる
- ECS / DB が壊れ続けない
- 負荷停止後に自然復旧する

## 9. Stop condition

次のどれかが起きたら、その run は停止する。

| 条件 | 対応 |
| --- | --- |
| 5xx rate が 5% を超えて継続 | 負荷停止 |
| timeout rate が 5% を超えて継続 | 負荷停止 |
| ECS task restart が発生 | 負荷停止して原因確認 |
| Aurora CPU が 90% 以上で継続 | 負荷停止 |
| DB connection が上限に張り付く | 負荷停止 |
| test data 以外に影響が出た疑い | 即停止 |
| security alert が出た | 即停止して関係者に連絡 |

初回は conservative に止める。限界まで攻めるのは、観測と復旧手順が固まってからにする。

## 10. 結果の残し方

run ごとに次を残す。

```text
run id:
date:
environment:
load generator:
scenario:
users:
streams:
duration:
tool:

results:
- StartMatchmakingV2 p50/p90/p95/p99:
- match notification p95:
- worker cycle p95:
- stream disconnect rate:
- 5xx rate:
- timeout rate:
- ECS CPU/memory:
- Aurora CPU/connections:

finding:
- 

next action:
- 
```

結果は issue、PR comment、または `docs/exec-plans/active/2026-05-04-load-testing.md` の進捗メモにリンクする。

## 11. 初回実施で作るとよいもの

初回は完璧な負荷基盤を作らない。次の 3 つがあればよい。

1. test user / token を作る script
2. 10 / 50 / 500 users を動かせる小さい Go load client
3. run 結果を保存する template

その後、必要に応じて `ghz` や k6 を足す。

## 12. よくある誤解

### 12.1 500 request と 500 users は同じではない

同じではない。Meshica の matching は user state を持つため、500 users を再現するには distinct user が必要である。

### 12.2 EC2 が高性能なら正しい負荷試験になるわけではない

高性能な EC2 は load generator bottleneck を避けるのに役立つが、scenario が現実とずれていれば意味が薄い。まず user journey を正しく作る。

### 12.3 最初から 3000 spike をやらない

3000 spike は最後に行う。smoke と baseline で観測できない状態のまま spike を実行すると、失敗しても原因がわからない。

### 12.4 平均 latency だけ見ない

昼ピークでは p95 / p99、timeout、stream disconnect、worker cycle、DB connection を見る。平均 latency が低くても、一部 user が長く待つなら体験は悪い。
