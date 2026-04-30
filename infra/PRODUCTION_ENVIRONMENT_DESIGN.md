# 本番環境構築 Design Doc

## 1. 目的

Meshica の本番環境を AWS 上に構築するための設計方針を定義する。

現時点の `infra/env/dev` は ECS/Fargate、Aurora PostgreSQL、Cognito、CloudFront + ALB + WAF、S3 画像配信、Service Connect、GitHub Actions OIDC を含む構成になっている。本番環境も基本構成は dev と同型にし、環境ごとに変わる値と本番特有の推奨設定を Terraform 上で明示的に分離する。

この文書はレビュー用の初期設計であり、実際の Terraform 実装前に以下を確定する。

- 本番用ドメイン、Route53 hosted zone、Cognito callback/logout URL
- 本番用 AWS account / state bucket / GitHub Actions role の分離方針
- 本番 DB の可用性、バックアップ、削除保護、メンテナンス window
- WAF、監視、アラート、ログ保持期間の運用基準
- `infra/env/common` を dev / prod で共有しても既存 dev 環境を壊さない運用方針

## 2. 対象範囲

対象:

- `infra/env/prod` の新設
- `infra/env/prod-ecr` の新設
- dev と共通利用する Terraform modules の本番向け parameter 設計
- 本番用 remote state、ECR、ECS、Aurora、Cognito、CloudFront、ALB、WAF、S3、IAM role の設計方針
- `infra/env/common` remote state を prod から参照する設計方針

対象外:

- backend / mobile / ml のアプリケーション実装変更
- GitHub Actions workflow の詳細実装
- AWS account 作成、Route53 zone 移管、Perman OIDC 本番 credential 発行などの手作業
- 本番データ移行、初期 seed、運用 runbook の詳細
- 本番専用 VPC の新設。本設計では将来的にも `infra/env/common` を共有する

## 3. 現状の dev 構成

現在の dev 環境は主に次の Terraform state に分かれている。

| state | 役割 |
| --- | --- |
| `infra/env/common` | VPC、public/private/private_db subnet、NAT Gateway |
| `infra/env/dev-ecr` | ECR repository、GitHub Actions OIDC role |
| `infra/env/dev` | ECS、ALB、CloudFront frontdoor、WAF、S3、Aurora、Cognito、Service Connect |

`dev` は `common` remote state から VPC と subnet を参照し、`dev-ecr` remote state から Go / Python ECR repository URL を参照する。

アプリケーション実行面は次の構成になっている。

- Go API: ECS/Fargate service、ALB target、CloudFront 経由で公開
- Python ML: ECS/Fargate service、Service Connect で Go / match-worker から gRPC 接続
- match-worker: ECS/Fargate service、Service Connect 経由で Python ML に接続
- Aurora PostgreSQL: private DB subnet、Secrets Manager 経由で DB 接続情報を ECS に注入
- Cognito: Perman OIDC provider 連携、Hosted UI endpoint を backend の login flow で利用
- Frontdoor: CloudFront + WAF + Route53 + S3 image assets + ALB origin
- Observability: Go task に ADOT Collector sidecar、CloudWatch Logs、X-Ray / CloudWatch Metrics 書き込み権限

## 4. 本番の基本方針

本番は dev と同じ module 群を使い、`env = "prod"` の環境として構築する。

基本方針:

- dev と同型の構成にして、環境差分は variables / tfvars / remote state key に閉じ込める。
- AWS account は dev / prod で同一 account を使う。
- VPC / subnet / NAT Gateway は既存の `infra/env/common` を dev と prod で共有し、将来的にも prod 専用 VPC は作らない。
- 本番追加 state は `infra/env/prod-ecr` と `infra/env/prod` の 2 つだけにする。
- `prod-common` は初期構築では作らない。
- 既存 dev 環境を壊さないことを最優先にし、`infra/env/common` の変更は原則行わない。
- 本番は dev と credential / application resource state を共有しない。ただし network base として `common` remote state は共有する。
- 削除保護、バックアップ、ログ保持、WAF、監視は dev より強い設定を標準にする。
- ALB は CloudFront からのみ到達できるようにし、origin verify header を継続利用する。
- ECS task は private subnet に配置し、public IP を付与しない。
- DB は private DB subnet に閉じ、ECS service security group と必要最小限の運用導線だけを許可する。
- 本番の手動 SSH bastion は原則無効にし、必要な場合も期限付き・CIDR 限定・レビュー済み tfvars で有効化する。

## 5. 推奨する state 分割

初期本番では `infra/env/common` を共有し、本番専用 state は `prod-ecr` と `prod` のみにする。

| state | 推奨 path | 備考 |
| --- | --- | --- |
| common | `infra/env/common` | 既存 VPC / subnet / NAT Gateway。dev と prod が参照する |
| prod-ecr | `infra/env/prod-ecr` | 本番 ECR repository と GitHub Actions deploy role |
| prod | `infra/env/prod` | 本番 ECS / ALB / CloudFront / WAF / S3 / Aurora / Cognito |

`prod` は `dev` と同様に `common` remote state から VPC / subnet IDs を参照する。

この方針の目的:

- 既存 dev 環境を壊さず、network layer の変更を最小化する
- NAT Gateway 追加による初期コスト増を避ける
- 本番構築対象を `prod-ecr` / `prod` に絞り、Terraform 実装とレビュー範囲を小さくする
- dev / prod の network base を固定し、環境差分を application resource 側へ閉じ込める

運用上の注意:

- `infra/env/common` の変更は dev / prod の両方へ影響するため、本番影響ありの変更としてレビューする。
- prod 用 Aurora security group は prod ECS security group だけを許可し、dev ECS security group は許可しない。
- dev / prod は同じ VPC 内に存在するため、security group の環境分離を本番保護の主な境界にする。

## 6. 環境差分

本番で dev から変えるべき主な値は以下。`infra/env/common` は共有するため、VPC / subnet / NAT Gateway は初期 prod 差分に含めない。

| 項目 | dev | prod 方針 |
| --- | --- | --- |
| `local.env` | `dev` | `prod` |
| AWS account | dev account | dev と同じ account |
| service runtime state key | `dev/terraform.tfstate` | `prod/terraform.tfstate` |
| ECR state key | `dev-ecr/terraform.tfstate` | `prod-ecr/terraform.tfstate` |
| common state key | `common/terraform.tfstate` | dev と同じ `common/terraform.tfstate` を参照 |
| ECR repository | `meshica-dev-*` | `meshica-prod-*` |
| image tag | `latest` | immutable tag / digest 推奨 |
| frontdoor record | `api-dev` | `api` または zone apex。prod domain は `dev` を外す |
| `alb_domain_name` | 空文字、または dev ALB origin FQDN | 初期は空文字。`https-only` 移行時に prod ALB origin FQDN を設定 |
| `route53_zone_name` | dev 用 zone | prod 用 zone |
| `api_origin_protocol_policy` | `http-only` | 初期は `http-only`。公開後に `https-only` へ移行検討 |
| CloudFront price class | `PriceClass_200` | 要件次第。国内中心なら `PriceClass_200`、全世界なら `PriceClass_All` |
| WAF Bot Control | `false` | `false`。初期は dev と同じ |
| WAF rate limit | `2000` | `2000`。初期は dev と同じ |
| S3 image bucket `force_destroy` | `true` | `false` |
| CloudWatch Logs retention | `7` days | `30` days |
| Aurora instance count | `1` | `2` |
| Aurora min ACU | `0` | `0.5` |
| Aurora max ACU | `1` | 初期 `2` 以上、負荷試験後に調整 |
| Aurora backup retention | `1` day | `7` days 以上 |
| Aurora final snapshot | skip | `skip_final_snapshot = false` 推奨 |
| Aurora deletion protection | `false` | `true` 推奨 |
| Performance Insights | `false` | `true` 推奨 |
| Aurora HTTP endpoint | `true` | `false` 推奨 |
| Bastion | 任意 | 原則 disabled |
| Cognito domain prefix | `meshica-dev` | `meshica` など本番専用 |
| Cognito callback URL | dev scheme / dev domain | production scheme / production domain |
| Auth provider | `cognito` | `cognito` 固定 |
| backend Cognito endpoint / client id / user pool id | dev Cognito 値 | prod Cognito 値 |
| Python ECS DB access | DB secrets なし、Aurora SG 許可なし | 初期は dev と同じ。Python から Aurora へ直接接続しない |
| Go ECS desired count | `1` | `2` |
| Python ECS desired count | `1` | `1` |
| match-worker desired count | `1` | `1` 固定 |

## 7. Network

### 7.1 VPC / Subnet

初期本番では本番用 VPC を新設しない。`prod` は `dev` と同じく `infra/env/common` remote state から次の値を参照する。

- VPC ID
- public subnet IDs
- private subnet IDs
- private DB subnet IDs

prod の ECS / ALB / Aurora / security group は `prod` state 側で新規作成する。VPC は共有するが、prod Aurora は prod ECS security group からのみ inbound を許可する。

`infra/env/common` の subnet / route table / NAT Gateway を変更すると dev と prod の両方へ影響するため、本番公開後の `common` 変更は本番影響ありとして扱う。

### 7.2 NAT Gateway

初期本番では `infra/env/common` の既存 NAT Gateway を共有する。現状 `common` は `nat_gateway_mode = "single"` であり、prod 追加によって NAT Gateway 台数は増やさない。

この方針のメリット:

- 追加 NAT Gateway の固定費を避けられる
- dev の network layer を変更せずに prod を追加できる
- 初期実装とレビュー範囲を小さくできる

リスク:

- NAT Gateway が単一 AZ に寄るため、その NAT 障害時に private subnet の outbound が影響を受ける
- `common` の NAT / route 変更が dev / prod 両方に波及する

本設計では将来的にも `infra/env/common` を共有する。NAT Gateway の冗長化が必要になった場合は、prod 専用 VPC ではなく `common` の `nat_gateway_mode = "per_az"` 化を別計画で検討する。

### 7.3 VPC Endpoint

初期構築では既存 NAT 経由を許容し、VPC endpoint は追加しない。VPC endpoint を `common` に追加すると dev / prod 両方の network layer 変更になるため、本番初期構築の範囲外にする。

安定運用フェーズでは以下の VPC endpoint 追加を検討する。

- ECR API / ECR Docker
- CloudWatch Logs
- Secrets Manager
- S3 gateway endpoint
- X-Ray

これにより NAT 依存と outbound cost を減らせる。

## 8. Frontdoor / ALB / WAF

本番も CloudFront を統一 frontdoor とし、API と画像配信を同一 FQDN 配下で扱う。

推奨:

- viewer TLS は CloudFront の ACM 証明書を us-east-1 で発行する
- ALB origin は CloudFront managed prefix list からのみ許可する
- CloudFront から ALB への接続は初期 `http-only` とし、初回構築の ACM / ALB HTTPS listener 複雑性を下げる
- 公開後に CloudFront から ALB への接続を `https-only` へ上げる場合は、ALB 用 ACM 証明書と prod ALB origin FQDN を追加する
- ALB は origin verify header を要求し、直接アクセスを拒否する
- WAF managed rules は dev と同様に有効化する
- Bot Control は初期 `false` とし、dev と同じ設定にする
- WAF rate limit は初期 `2000` とし、dev と同じ設定にする
- CloudFront access logs / WAF logs は本番では有効化を検討する

現状 module は CloudFront distribution と WAF を作成しているが、access log 出力先は未実装。初期本番では必須とはしないが、障害調査と不正アクセス調査のため追加候補にする。

prod の Route53 domain は dev domain から `dev` を外したものを使う。例えば dev が `dev.tech11-handson.ca26.ca-developers.io` の場合、prod は `tech11-handson.ca26.ca-developers.io` を使う。

## 9. ECS / Service Connect

dev と同じ 3 service を本番にも作る。

- `go`: public API
- `python`: ML gRPC service
- `match-worker`: matchmaking batch worker

本番推奨:

- Go API desired count は `2`
- Python ML desired count は `1`
- match-worker desired count は `1` 固定
- CPU / memory は dev 初期値を踏襲し、負荷試験後に調整する
- ECS Exec は原則 disabled。必要時だけ break-glass 手順で有効化する
- deploy は immutable image tag か digest を使い、`latest` 参照は避ける

現状 `dev` の container definition は ECR image に `:latest` を使っている。本番では GitHub Actions が task definition を更新するときに commit SHA tag か image digest を指定する方針にする。

## 10. Aurora PostgreSQL

本番 Aurora は dev より強い保護設定にする。

推奨初期値:

| 項目 | 値 |
| --- | --- |
| engine | `aurora-postgresql` |
| engine version | dev と同じ `16.4` から開始。更新は別途計画 |
| instance count | `2` |
| serverless min ACU | `0.5` |
| serverless max ACU | `2` 以上 |
| backup retention | `7` days 以上 |
| deletion protection | `true` 推奨 |
| skip final snapshot | `false` 推奨 |
| Performance Insights | `true` 推奨 |
| HTTP endpoint | `false` 推奨 |
| storage encrypted | `true` |

Aurora の AWS SLA は、Aurora cluster が 2 つ以上の Availability Zone にまたがる Multi-AZ Cluster の場合、Monthly Uptime Percentage 99.99% である。`instance_count = 2` は冗長化のために採用するが、SLA 上の Multi-AZ Cluster として扱うには、2 つの instance が異なる AZ に配置されていることを apply 後に確認する。

`deletion_protection = true` と `skip_final_snapshot = false` は、本番 DB の誤削除や Terraform 操作ミスに備えるため dev と差分を持たせる。Performance Insights は障害調査時の DB bottleneck 特定のため有効化を推奨する。`enable_http_endpoint` は Data API を使う運用がなければ入口を増やさないため `false` を推奨する。

DB への ingress は以下に限定する。

- Go ECS security group
- match-worker ECS security group
- 必要時のみ bastion security group

Python ML service は現状 DB 直接接続不要のため許可しない。

## 11. Cognito / Perman OIDC

本番 Cognito は dev と別 user pool / domain / app client とする。

本番で確定が必要な値:

- Cognito domain prefix
- mobile production callback URL: `meshica://auth/callback`
- mobile production logout URL: `meshica://auth/logout`
- web/admin callback URL が必要か
- Perman OIDC の本番 client_id / client_secret
- scope: `openid email profile` を継続するか
- backend の `AUTH_START_LOGIN_COGNITO_AUTHORIZATION_ENDPOINT`
- backend の `AUTH_START_LOGIN_COGNITO_CLIENT_ID`
- backend の `AUTH_SYNC_IDENTITY_COGNITO_USER_POOL_ID`
- backend の `AUTH_START_LOGIN_CALLBACK_URL_MOBILE`

Perman OIDC credential は Secrets Manager に JSON で格納し、Terraform は secret value を参照する。secret 名は `meshica-prod-perman-oidc-credentials` のように環境名を含める。

## 12. S3 Image Assets

本番画像 bucket は CloudFront OAC 経由の read のみにする。

推奨:

- `force_destroy = false`
- bucket versioning enabled
- public access block enabled
- object ownership は BucketOwnerEnforced
- CORS allowed origins は本番 FQDN と mobile upload 要件に合わせて最小化
- lifecycle rule は要検討。古い avatar を残すか削除するかは product / privacy 方針に依存する

ECS task role の S3 権限は現状 `users/*/avatars/*` の `PutObject` / `GetObject` に限定されている。この方針を本番でも維持する。

## 13. IAM / GitHub Actions

本番 deploy role は dev deploy role と分ける。

推奨:

- `prod-ecr` state で本番 ECR と GitHub Actions OIDC role を作成する
- OIDC trust policy は repository と branch / environment を絞る
- 本番 deploy は GitHub Environment protection rule で reviewer 承認を必須にする
- ECR push、ECS update、migration task 実行、Secrets Manager describe など権限を用途別に最小化する
- `iam:PassRole` は `meshica-prod-*` role のみに絞る

本番 migration 実行権限は通常 deploy と同じ role に含めるか、migration 専用 role に分けるかをレビューで決める。

## 14. Observability

dev と同じ ADOT sidecar を本番でも使い、CloudWatch / X-Ray へ送る。

本番で追加検討するもの:

- CloudWatch alarm
  - ALB 5xx
  - ECS service running task count
  - ECS CPU / memory
  - Aurora CPU / ACU / connection count / storage
  - match-worker error logs
  - WAF blocked request spike
- CloudWatch Logs retention 30 days
- X-Ray sampling rate の本番向け調整
- CloudFront / WAF / ALB access logs の保存先
- dashboard の作成

初期構築では alarm が未整備でも Terraform apply は可能にする。ただし本番公開前の checklist では必須項目として扱う。

## 15. Secrets / Configuration

本番の secret は dev と共有しない。

本番で Secrets Manager 管理するもの:

- Aurora master password
- Perman OIDC client_id / client_secret
- 必要に応じて外部 API credential

ECS environment variable に直書きしてよいもの:

- region
- service endpoint
- auth provider type
- callback URL
- non-secret な bucket name / URL base

本番で Terraform hardcode すべきでないもの:

- Cognito app client id / user pool id のうち、module output から参照できるもの
- secret value
- image tag
- 手動発行 certificate ARN。ただし既存証明書を使う場合は tfvars で明示する

## 16. Terraform 実装方針

### 16.1 新規ディレクトリ

追加するディレクトリは次の 2 つに限定する。

```text
infra/env/prod-ecr/
infra/env/prod/
```

`prod-common` は初期構築では作らない。VPC / subnet / NAT Gateway は既存の `infra/env/common` を参照する。

### 16.2 prod-ecr

`infra/env/dev-ecr` と同型にする。

差分:

- `local.env = "prod"`
- backend state key は `prod-ecr/terraform.tfstate`
- role name / repository name は `prod`
- GitHub Actions OIDC trust は本番 deploy branch / environment に限定

### 16.3 prod

`infra/env/dev` と同型にし、次の差分を variables に出す。

- `common` remote state key は dev と同じ `common/terraform.tfstate`
- CloudWatch Logs retention 30 days
- ECS desired count: Go `2`, Python `1`, match-worker `1`
- ECS CPU / memory
- image tag / digest
- Aurora backup / deletion protection / instance count / ACU
- Cognito callback/logout URLs
- Cognito generated valuesの参照方法
- WAF Bot Control / rate limit
- S3 force destroy
- bastion enable flag

dev の `main.tf` には Cognito endpoint / client id / user pool id が一部 hardcode されている。本番では module outputs から参照できるものは output 化し、hardcode を避ける。

prod の Aurora `allowed_security_group_ids` は、初期構築では Go ECS security group と match-worker ECS security group のみにする。Python ECS security group は、Python service が Aurora へ直接接続する設計になった時点で別途追加する。

## 17. 本番公開前 Checklist

- `terraform plan` の差分をレビュー済み
- 本番 Route53 record / ACM validation が完了
- Cognito Hosted UI login / logout が mobile production scheme で通る
- Backend `StartLogin` / `SyncIdentity` / authenticated API が本番 Cognito token で通る
- ECS Go / Python / match-worker が healthy
- ALB health check が green
- CloudFront 経由の `/health` が 200
- ALB 直アクセスが origin verify header なしで拒否される
- Aurora deletion protection が有効
- Aurora backup retention が 7 days 以上
- S3 image bucket `force_destroy = false`
- CloudWatch Logs retention が本番値
- GitHub Actions 本番 deploy に reviewer 承認がある
- 本番 DB migration 手順が確認済み
- rollback 手順が確認済み
- 最低限の alarm が有効

## 18. 未決事項

レビューで決める事項:

- 本番 FQDN と Route53 hosted zone の最終値
- CloudFront から ALB への origin protocol を将来 `https-only` にするか、その場合の ALB certificate 運用
- CloudFront / WAF / ALB access logs の保存先と保持期間
- Bastion を本番に作るか、ECS task / SSM / migration runner に寄せるか
- Terraform state bucket / lock の本番運用
- mobile production build の API endpoint / Cognito URL / callback URL の最終値

## 19. 初期実装ステップ案

1. 本番 FQDN、state bucket、Route53 zone を確定する。
2. `prod-ecr` を作り、本番 ECR と GitHub Actions role を作る。
3. Perman OIDC 本番 credential を Secrets Manager に投入する。
4. `prod` を作り、`common` remote state 参照、Cognito、Aurora、ECS、Frontdoor を plan する。
5. `prod` の hardcode 値を module output / variables に置き換えながら apply 可能にする。
6. migration runner と初期 migration を本番で実行する。
7. health check、login flow、authenticated API、matchmaking flow を疎通する。
8. alarm / dashboard / access log を設定する。
9. 本番公開 checklist を満たしてから DNS / mobile endpoint を切り替える。

## 20. Prod 反映手順

prod 反映は Terraform と CI/CD を分けて進める。Terraform コマンドは人間が実行する。

### 20.1 初回構築

1. `infra/env/prod-ecr` を apply する。

   ```bash
   cd infra/env/prod-ecr
   terraform init
   terraform plan
   terraform apply
   ```

2. GitHub Environment `production` を作成し、本番 deploy reviewer を設定する。

3. GitHub Environment `production` の secret に `IAM_ARN_TO_PUSH_IMAGE` を設定する。値は `infra/env/prod-ecr` の `github_actions_role_arn` output を使う。

4. `.github/workflows/ecr.yaml` を `environment=prod` / `build_target=<release target>` / `deploy_to_ecs=false` で実行し、Go / Python image を prod ECR に push する。

   image tag は workflow 内で `<build_target>-<short_commit_id>` として生成される。prod Terraform の `go_image_tag` / `python_image_tag` には、この tag を指定する。

   既存 `ecr.yaml` に GitHub Environment 指定がない場合は、prod role の OIDC subject 制限と合うように job へ `environment: production` を追加してから実行する。

   初回構築時点では prod ECS cluster / service / Aurora secret がまだ存在しないため、`deploy_to_ecs=false` にして ECR push だけを行う。`deploy_to_ecs=true` は `infra/env/prod` apply 後の通常リリースで使う。

5. `infra/env/prod` を OIDC disabled のまま初回 apply する。

   ```bash
   cd infra/env/prod
   terraform init
   terraform plan \
     -var='go_image_tag=<go-image-tag>' \
     -var='python_image_tag=<python-image-tag>'
   terraform apply \
     -var='go_image_tag=<go-image-tag>' \
     -var='python_image_tag=<python-image-tag>'
   ```

   初回 apply では `cognito_oidc_credentials_enabled = false` のため、Cognito User Pool / Client / Domain と Secrets Manager secret の器だけを作る。

6. Secrets Manager の `meshica-prod-perman-oidc-credentials` に Perman OIDC credential を投入する。

   secret string は次の JSON 形式にする。

   ```json
   {
     "client_id": "...",
     "client_secret": "..."
   }
   ```

7. OIDC provider を有効化して `infra/env/prod` を再 apply する。

   ```bash
   terraform plan \
     -var='go_image_tag=<go-image-tag>' \
     -var='python_image_tag=<python-image-tag>' \
     -var='cognito_oidc_credentials_enabled=true'
   terraform apply \
     -var='go_image_tag=<go-image-tag>' \
     -var='python_image_tag=<python-image-tag>' \
     -var='cognito_oidc_credentials_enabled=true'
   ```

8. `.github/workflows/backend-db-migrate.yaml` を `environment=prod` / `image_tag=<go-image-tag>` で実行し、prod Aurora に migration を適用する。

9. health check と認証疎通を確認する。

   - CloudFront 経由の `/health`
   - ALB target health
   - ECS Go / Python / match-worker service stability
   - Cognito Hosted UI login / logout
   - `StartLogin` / `SyncIdentity`
   - authenticated API
   - matchmaking flow

### 20.2 通常リリース

1. release 対象 commit / tag を決める。
2. `.github/workflows/ecr.yaml` を `environment=prod` / `build_target=<release target>` / `deploy_to_ecs=true` で実行する。
3. workflow が push した image tag を記録する。
4. 必要な DB migration がある場合は `.github/workflows/backend-db-migrate.yaml` を `environment=prod` / `image_tag=<go-image-tag>` で実行する。
5. ECS service 更新は既存 `ecr.yaml` workflow が実行する。
6. CloudFront 経由の `/health`、ECS service stability、主要 API を確認する。

### 20.3 CI/CD の注意点

- prod ECR は immutable tag を使うため、同じ image tag の再 push は失敗する。同じ commit を再利用する場合は、既存 tag を使って deploy する。
- prod deploy role は GitHub OIDC subject を `environment:production` に絞る。prod へ push/deploy する workflow job は GitHub Environment `production` を使う必要がある。
- `ecr.yaml` は dev では `latest` tag も push するが、prod では `latest` を push しない。prod の task definition は `<build_target>-<short_commit_id>` の immutable tag を使う。
- 初回 prod image push は `deploy_to_ecs=false` にする。prod ECS service が作成済みの通常リリースでは `deploy_to_ecs=true` にする。
- `backend-db-migrate.yaml` は `image_tag` 入力を必須とし、prod では `latest` ではなく Go image の immutable tag を指定する。
- 既存 workflow が GitHub Environment `production` を使っていない場合、prod 反映前に workflow 側の `environment` 設定を追加する。
- Terraform と workflow の責務を分ける。Terraform は基盤と初期 task definition を管理し、通常リリース時の ECS task definition 更新は GitHub Actions が行う。

## 21. レビュー観点

- dev と同型にする範囲が過不足ないか
- `infra/env/common` 共有で dev を壊さない運用制約が明確か
- 本番だけ強くする設定が妥当か
- コスト増になる設定に明示的な判断ポイントがあるか
- secret / credential / state が dev と混ざらないか
- Terraform 実装時に hardcode が残りにくい設計になっているか
- release 前 checklist が実運用に耐える粒度か
