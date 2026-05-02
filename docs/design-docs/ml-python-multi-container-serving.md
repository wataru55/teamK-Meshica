# ML Python Multi-Container Serving

- Status: Implemented pending deploy
- 関連 issue: TBD
- 対応する exec plan: [docs/exec-plans/active/2026-05-01-ml-python-multi-container-serving.md](/Users/s28022/src/github.com/CARookiesTraining2026/fresh26-team-k/docs/exec-plans/active/2026-05-01-ml-python-multi-container-serving.md)
- 対象領域: `ml`, `infra`, `backend`

## 1. 背景

現行 dev 環境では `meshica-python-dev-service` が `ml/match-maker` 用の Python gRPC server を ECS Fargate 上で提供し、Service Connect の `python:50051` として `match-worker` から呼ばれている。

一方、`ml/destination-recommender/` と `ml/topic-generator/` はそれぞれ Dockerfile と gRPC server 実装を持つが、まだ ECS に deploy されていない。短期的には dev / MVP 検証を優先し、既存 Python ECS service の task definition に複数 container として同居させる。

## 2. ゴール / 非ゴール

### ゴール

- 既存 `meshica-python-<env>-service` の task definition に、次の 3 container を同居させる。
  - `python-ml`: 既存 match-maker
  - `destination-recommender`
  - `topic-generator`
- 各 container は独立した image / command / port を持つ。
- ECS Service Connect で各 gRPC endpoint を名前解決できる。
- backend から destination recommender を gRPC で呼べる。
- topic-generator は ECS 上で起動できる状態にする。
- 800 users/day 想定の dev / MVP 初期利用に耐える resource sizing を定義する。

### 非ゴール

- 3 service への ECS service 分離。
- topic-generator を backend の product flow に組み込む実装。
- proto schema の変更。
- destination-recommender / topic-generator の推薦品質改善。
- LLM / Google Maps API の credential 発行手順そのもの。
- production 用の autoscaling / capacity planning 完成。

## 3. 採用方針

1 task definition に 3 container を置く multi-container 構成を採用する。

理由:

- 既存の Python ECS service / Service Connect namespace / deploy 導線を活用できる。
- 800 users/day 想定では、party 単位呼び出しなら当面は 1 service の水平 scaling で吸収しやすく、個別 scaling の必要性がまだ低い。
- service 分離に比べて Terraform / CI 変更を小さく始められる。

制約:

- deploy 単位は 3 container で共有される。
- task resource は共有される。
- essential container の failure は task replacement につながる。
- 各 component の logs / metrics は container name と stream prefix で識別する必要がある。

## 4. ECS 構成

### 4.1 Task

既存の `meshica-python-<env>-task` を multi-container task とする。

推奨 task resource:

| 環境 | task cpu | task memory |
|---|---:|---:|
| dev 最小 | 1024 | 2048 |
| 800 users/day 初期推奨 | 2048 | 4096 |

800 users/day は、4 人 party 換算なら約 200 party/day である。呼び出しが party 単位なら常時負荷は小さいが、昼休みなどの短時間集中と LLM / Google Maps の外部 API 待ちを考慮し、初期値は `2048 / 4096` とする。`1024 / 2048` は動作検証用の最小構成に留める。

初期 desired count は `1` とする。CloudWatch で memory utilization、task restart、LLM timeout、gRPC latency を見て、ピーク時に詰まる場合は desired count を `2` へ上げる。multi-container 構成では 3 container がまとめて scale するため、特定 container だけが継続的に詰まる場合は個別 ECS service 分離へ進む。

### 4.2 Containers

| container | image | port | 役割 |
|---|---|---:|---|
| `python-ml` | `meshica-<env>-python:<tag>` | 50051 | 既存 match-maker |
| `destination-recommender` | `meshica-<env>-destination-recommender:<tag>` | 50052 | 目的地推薦 |
| `topic-generator` | `meshica-<env>-topic-generator:<tag>` | 50053 | 会話トピック生成 |

container resource 目安:

| container | cpu | memory |
|---|---:|---:|
| `python-ml` | 256 | 512 |
| `destination-recommender` | 512 | 1024-1536 |
| `topic-generator` | 512 | 1024-1536 |

LLM 呼び出しは CPU bound より外部 API 待ちが中心なので、memory と timeout を優先して観測する。

## 5. Port / Service Connect

Service Connect alias は次を使う。

| service name | port | 呼び出し元 |
|---|---:|---|
| `python` | 50051 | `match-worker` |
| `destination-recommender` | 50052 | `go-api` |
| `topic-generator` | 50053 | 将来の backend worker / API |

`destination-recommender` は既定 port が 50051 のため、ECS では command override または env 対応により `--port 50052` で起動する。

`topic-generator` は既定 port が 50053 なので、そのまま利用できる。

## 6. ECR / Build / Deploy

既存 `python` image に加え、次の ECR repository / image push を追加する。

- `meshica-<env>-destination-recommender`
- `meshica-<env>-topic-generator`

それぞれ既存 Dockerfile を使う。

- `ml/destination-recommender/Dockerfile`
- `ml/topic-generator/Dockerfile`

deploy workflow は、3 image を push した上で `meshica-python-<env>-task` の task definition に image tag を埋め込み、`meshica-python-<env>-service` を更新する。

## 7. Environment / Secrets

共通 DB secrets:

- `DB_HOST`
- `DB_PORT`
- `DB_NAME`
- `DB_USER`
- `DB_PASSWORD`
- `DB_SSLMODE=require`
- `USER_REPOSITORY_PROVIDER=sqlalchemy`

destination-recommender:

- `ANTHROPIC_API_KEY`
- `GOOGLE_MAPS_API_KEY`
- `LLM_PROVIDER=anthropic`
- `LLM_MODEL_NAME`
- `LLM_MAX_TOKENS`
- `LLM_TIMEOUT_SECONDS`
- `SEARCH_NEARBY_PROVIDER=google`

topic-generator:

- `ANTHROPIC_API_KEY`
- `LLM_PROVIDER=anthropic`
- `LLM_MODEL_NAME`
- `LLM_MAX_TOKENS`
- `LLM_TIMEOUT_SECONDS`
- `GRPC_PORT=50053`

API keys は Secrets Manager から ECS secrets として渡す。Terraform state に平文を置かない。

Secret 名:

- `meshica-<env>-anthropic-api-key`
- `meshica-<env>-google-maps-api-key`

## 8. Backend 連携

backend は destination recommender 用に `DESTINATION_RECOMMENDER_PROVIDER` と `DESTINATION_RECOMMENDER_ENDPOINT` を持つ。

dev では次を設定する。

```env
DESTINATION_RECOMMENDER_PROVIDER=grpc
DESTINATION_RECOMMENDER_ENDPOINT=destination-recommender:50052
```

topic-generator は proto と Python server は存在するが、現時点で backend 側の呼び出し実装は未確認である。ECS deploy は可能にするが、product flow へ組み込むには backend 側の usecase / infra adapter / route または worker の追加設計が必要。

## 9. Security Group / Aurora

既存 Python ECS security group は現状 `50051` のみを許可している。multi-container 化では `50052`, `50053` も許可する。

Aurora へ接続する component は `destination-recommender` と `topic-generator` である。Aurora 側 allowed security group に Python ECS security group を追加する。

egress は外部 API 呼び出しのため `0.0.0.0/0` を維持する。

## 10. Observability

CloudWatch Logs は container ごとに識別できるようにする。

推奨 log stream prefix:

- `match-maker`
- `destination-recommender`
- `topic-generator`

OpenTelemetry は必須ではないが、topic-generator README にある ADOT 設定は将来導入候補とする。

最低限見る metric:

- task restart count
- container exit reason
- memory utilization
- CPU utilization
- gRPC latency
- LLM timeout / fallback rate
- Google Maps API error rate
- peak window request count

## 11. 障害分離と将来の service 分離条件

次のいずれかに該当したら、multi-container task から個別 ECS service へ分離する。

- destination-recommender または topic-generator の restart が match-maker の可用性へ影響する。
- LLM / Google Maps 呼び出しの負荷が task resource を圧迫する。
- 個別 scaling が必要になる。
- deploy 頻度が component ごとに大きく異なる。
- production traffic で SLO を定義する。
- 800 users/day のピーク時間帯で desired count 2 でも latency / timeout が許容値を超える。

分離後の想定:

- `meshica-python-<env>-service`: match-maker
- `meshica-destination-recommender-<env>-service`
- `meshica-topic-generator-<env>-service`

## 12. テスト観点

- Docker image build が各 subproject で成功する。
- ECS task definition に 3 container / 3 portMappings が入る。
- Service Connect で `python:50051`, `destination-recommender:50052`, `topic-generator:50053` が解決できる。
- `match-worker` が既存どおり `python:50051` へ接続できる。
- backend が `DESTINATION_RECOMMENDER_ENDPOINT=destination-recommender:50052` で gRPC 接続できる。
- destination-recommender が Aurora / Anthropic / Google Maps に接続できる。
- topic-generator が Aurora / Anthropic に接続できる。
- LLM / Google Maps failure 時に fallback または gRPC error が想定どおり返る。
- task memory / restart が安定している。

## 13. 未確定事項

- API key secret value の投入手順。
- 800 users/day のピーク集中率。初期 task resource は `2048/4096` とする。
- topic-generator を呼ぶ backend 側 feature の入口。
- health check を gRPC health protocol で実装するか、ECS 起動確認だけに留めるか。
