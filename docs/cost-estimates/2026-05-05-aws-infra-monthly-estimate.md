# 2026-05-05 AWS Infrastructure Monthly Cost Estimate

- Status: Draft
- Target environment: prod
- Region: `ap-northeast-1` unless noted
- Currency: USD
- JPY conversion: `1 USD = 155 JPY` as a rough display rate
- Billing month: `730 hours`
- Current AWS forecast captured on: 2026-05-05

## Purpose

1 日あたり約 500 active users、1 か月あたり約 10,000 users が利用する前提で、Terraform 上の AWS infrastructure が 1 か月あたりいくらになるかを概算する。

この見積もりは production 相当の Terraform を対象にする。負荷試験用の dev load-test Go ECS service、load-test ALB、load generator EC2 は本番運用コストから除外する。

## Executive Summary

2026-05-05 時点の AWS console では、当月コストは `$38.12`、予測される月末コストは `$253.64` と表示されている。

したがって、現時点の見積もりは 3 段階で読む。

| Estimate type | Monthly USD | Monthly JPY rough | Meaning |
|---|---:|---:|---|
| Current AWS forecast | `$253.64` | `39,314 JPY` | 2026-05-05 時点の AWS console 予測。現状の実利用ベース。 |
| Terraform-based infra estimate, excluding Cognito 10,000 MAU | `$431.50` | `66,883 JPY` | production Terraform の常時稼働 infrastructure を保守的に積んだ値。 |
| Terraform-based estimate, including 10,000 federated MAU | `$580.75` | `90,016 JPY` | 10,000 users/month が Cognito OIDC federation MAU として課金される場合の上振れ込み。 |

`$580.75 / month` は「現在の実績予測」ではなく、「10,000 monthly users が federated MAU として課金される前提を含めた保守見積もり」である。

現状の AWS forecast との差分が大きい主な理由:

- まだ 10,000 federated MAU 相当の Cognito cost が発生していない可能性が高い。
- Terraform-based estimate は ECS / Aurora / NAT / ALB などを production 常時稼働前提で積んでいる。
- 5 月 5 日時点では、本番相当 traffic や 500 active users/day がまだ継続発生していない可能性がある。
- Cost Explorer の service grouping では ECS/Fargate や VPC 系 cost が `EC2 - Other` / `その他` に見える場合がある。

## Important Assumptions

- 主要なアプリ traffic は昼の 2 時間程度に集中する。
- 営業日は 22 日/月とする。
- Aurora は `serverless_max_capacity = 3`。
- Aurora writer は昼ピーク時に `3 ACU` まで上がり、reader は `0.5 ACU` のままと仮定する。
- それ以外の時間は prod の 2 instances がそれぞれ `0.5 ACU` で維持されると仮定する。
- CloudFront / ALB / NAT / S3 / CloudWatch Logs のデータ量は実測がないため、低〜中程度の仮値を置く。
- Cognito は Perman OIDC federation を使う前提で、federated MAU として見積もる。
- Anthropic / Google Maps など外部 SaaS API 利用料は AWS infrastructure cost ではないため含めない。
- AWS free tier はチーム/アカウント状況に依存するため、原則として見積もりから控除しない。ただし Cognito federation の 50 MAU free は単価計算上明示する。

## Terraform Resource Summary

### Common VPC

Source: `infra/env/common/main.tf`

- VPC
- Public subnets: 2
- Private subnets: 2
- Private DB subnets: 2
- NAT Gateway: `single`
- Elastic IP for NAT Gateway: 1
- Internet Gateway / route tables / security groups

### Prod ECS

Source: `infra/env/prod/main.tf`

| Service | Desired count | Task CPU | Task memory | Notes |
|---|---:|---:|---:|---|
| Go API | 2 | 1 vCPU | 2 GB | ALB target, Service Connect |
| Python ML | 1 | 2 vCPU | 4 GB | `python-ml`, `destination-recommender`, `topic-generator` in one task |
| Match worker | 1 | 0.5 vCPU | 1 GB | 10 sec interval worker |

Total Fargate allocation:

- vCPU: `2 * 1 + 1 * 2 + 1 * 0.5 = 4.5 vCPU`
- Memory: `2 * 2 + 1 * 4 + 1 * 1 = 9 GB`

### Prod Aurora

Source: `infra/env/prod/main.tf`

- Aurora PostgreSQL 16.4
- Serverless v2
- `serverless_min_capacity = 0.5`
- `serverless_max_capacity = 3`
- `instance_count = 2`
- Backup retention: 7 days
- Performance Insights: enabled

### Prod Edge / API

Source: `infra/env/prod/main.tf`, `infra/modules/frontdoor/main.tf`

- CloudFront distribution
- CloudFront Function
- WAFv2 Web ACL for CloudFront
- S3 image bucket
- Public ALB
- ACM certificates
- Route53 records

### Prod Auth / Secrets / Logs

- Cognito User Pool / Hosted UI / OIDC IdP
- Secrets Manager:
  - Aurora master password
  - Cognito OIDC credentials
  - Anthropic API key
  - Google Maps API key
- CloudWatch Logs:
  - `/ecs/meshica-prod/go`
  - `/ecs/meshica-prod/python`
  - `/ecs/meshica-prod/match-worker`

### Prod ECR

Source: `infra/env/prod-ecr/main.tf`

- `meshica-prod-web`
- `meshica-prod-python`
- `meshica-prod-destination-recommender`
- `meshica-prod-topic-generator`
- `meshica-prod-go`

## Unit Prices Used

The following unit prices were taken from AWS Price List API on 2026-05-05.

| Service | Unit | Price |
|---|---:|---:|
| ECS Fargate Linux x86 vCPU | vCPU-hour | `$0.05056` |
| ECS Fargate Linux x86 memory | GB-hour | `$0.00553` |
| Aurora Serverless v2 PostgreSQL | ACU-hour | `$0.15` |
| Aurora storage | GB-month | `$0.12` |
| Aurora I/O | 1 request | `$0.00000024` |
| NAT Gateway | hour | `$0.062` |
| NAT Gateway data processing | GB | `$0.062` |
| Public IPv4 in-use address | IP-hour | `$0.005` |
| Application Load Balancer | hour | `$0.0243` |
| ALB LCU | LCU-hour | `$0.008` |
| ALB data processed | GB | `$0.008` |
| CloudWatch Logs ingest | GB | `$0.76` |
| CloudWatch Logs storage | GB-month | `$0.033` |
| Secrets Manager secret | secret-month | `$0.40` |
| Secrets Manager API request | request | `$0.000005` |
| ECR storage | GB-month | `$0.10` |

Additional public pricing used:

- WAFv2: `$5` per Web ACL-month, `$1` per rule-month, `$0.60` per million requests.
- Cognito OIDC/SAML federation: first 50 MAUs free, then `$0.015` per MAU.
- Route53 hosted zone: about `$0.50` per hosted zone-month.

## Monthly Cost Estimate

### Current AWS Forecast

AWS console snapshot on 2026-05-05:

| Item | Amount |
|---|---:|
| Month-to-date cost | `$38.12` |
| Forecasted month-end cost | `$253.64` |
| Saving opportunity shown by AWS | `$71.87 / month` |

この値は、現状の AWS usage をベースにした予測である。現在の実態を見るにはこの値が最も近い。

一方で、将来の 10,000 monthly users / 500 active users per day がまだ発生していない場合、その増加分はこの forecast には十分に反映されない。

### Terraform-Based Baseline Estimate

| Resource | Formula / assumption | Monthly USD |
|---|---|---:|
| ECS Fargate | `4.5 vCPU * 730h * $0.05056 + 9GB * 730h * $0.00553` | `$202.42` |
| Aurora Serverless v2 compute | Baseline `1 ACU * 686h` + lunch peak `3.5 ACU * 44h`, then `* $0.15` | `$126.00` |
| Aurora storage | `20GB * $0.12` | `$2.40` |
| Aurora I/O | `10M requests * $0.24 / 1M` | `$2.40` |
| NAT Gateway | `1 NAT * 730h * $0.062` | `$45.26` |
| NAT Gateway data processing | `20GB * $0.062` | `$1.24` |
| NAT public IPv4 | `1 IP * 730h * $0.005` | `$3.65` |
| Application Load Balancer | `730h * $0.0243` | `$17.74` |
| ALB LCU | `1 LCU * 730h * $0.008` | `$5.84` |
| ALB data processing | `10GB * $0.008` | `$0.08` |
| CloudFront | `10GB Japan egress + 1M HTTPS requests` rough estimate | `$2.34` |
| WAFv2 | `1 Web ACL + 4 rules + 1M requests` | `$9.60` |
| Cognito federation | `(10,000 MAU - 50 free) * $0.015` | `$149.25` |
| Secrets Manager | `4 secrets * $0.40`, request cost negligible | `$1.60` |
| CloudWatch Logs | `10GB ingest * $0.76 + 10GB stored * $0.033` | `$7.93` |
| S3 image bucket | `10GB storage + small request volume` rough estimate | `$0.50` |
| ECR | `20GB total image storage * $0.10` | `$2.00` |
| Route53 | hosted zone / queries rough estimate | `$0.50` |

Estimated total:

```text
$580.75 / month
```

JPY rough estimate:

```text
$580.75 * 155 = 90,016 JPY / month
```

If Cognito 10,000 federated MAU is excluded:

```text
$580.75 - $149.25 = $431.50 / month
$431.50 * 155 = 66,883 JPY / month
```

### Range

実測前の概算なので、運用上の見積もりレンジは次のように見る。

| Case | Monthly USD | Monthly JPY rough |
|---|---:|---:|
| Current AWS forecast | `$254` | `39,370 JPY` |
| Terraform estimate without Cognito MAU | `$432` | `66,960 JPY` |
| Terraform estimate with 10,000 Cognito federated MAU | `$581` | `90,055 JPY` |
| Higher logs / higher NAT / both Aurora instances scale during peak | `$650` | `100,750 JPY` |

## Key Cost Drivers

### 1. ECS Fargate

Fargate が最大の固定費で、約 `$202 / month`。

理由:

- Go API が 2 tasks 常時稼働。
- Python task が 2 vCPU / 4GB で常時稼働。
- Match worker も 0.5 vCPU / 1GB で常時稼働。

月額削減を狙うなら、最初に見るべきは ECS desired count / task size である。

### 2. Cognito Federation

10,000 MAU で Perman OIDC federation として課金される場合、約 `$149 / month`。

これは「Cognito native user pool user」ではなく「OIDC/SAML federated user」として扱われる想定である。実際の請求カテゴリは AWS Billing で確認する。

もし実際の MAU が 8,000 なら:

```text
(8,000 - 50) * $0.015 = $119.25 / month
```

### 3. Aurora Serverless v2

prod は `instance_count = 2` なので、最低でも合計 `1 ACU` を常時維持する。

見積もりでは:

- 通常時: writer `0.5 ACU` + reader `0.5 ACU`
- 昼ピーク: writer `3 ACU` + reader `0.5 ACU`

これで約 `$126 / month`。

もし昼ピーク時に reader も `3 ACU` まで上がる場合:

```text
通常時 1 ACU * 686h + ピーク 6 ACU * 44h = 950 ACU-hour
950 * $0.15 = $142.50 / month
```

### 4. NAT Gateway

single NAT Gateway でも hourly charge だけで約 `$45 / month`。

Data processing は 20GB/月なら約 `$1.24` で小さい。NAT は固定費寄りの resource である。

### 5. ALB

ALB は hourly charge だけで約 `$17.74 / month`。LCU を 1 LCU 平均で置くと合計約 `$23.66 / month`。

### 6. WAF

Web ACL と 4 rules で、request が少なくても約 `$9 / month` の固定費が出る。

## Scale Summary

2,000 users/month と 8,000 users/month の差で大きく変わるのは、主に Cognito federation MAU である。

ECS Fargate、Aurora、NAT Gateway、ALB、WAF は、この規模差ではほぼ固定費として見る。もちろん実 traffic が増えれば CloudFront / ALB / NAT data processing、CloudWatch Logs、Aurora I/O は増えるが、今回の規模では月額全体に対する影響は Cognito MAU ほど大きくない。

### 2,000 Users/Month

Cognito federation MAU:

```text
(2,000 MAU - 50 free) * $0.015 = $29.25 / month
```

Current AWS forecast をベースにする場合:

```text
$253.64 + $29.25 = $282.89 / month
$282.89 * 155 = 43,848 JPY / month
```

Terraform-based infra estimate をベースにする場合:

```text
$431.50 + $29.25 = $460.75 / month
$460.75 * 155 = 71,416 JPY / month
```

Budget range:

```text
Current usage basis: about 44,000 JPY / month
Conservative Terraform basis: about 71,000 JPY / month
Practical budget: 50,000 - 70,000 JPY / month
```

### 8,000 Users/Month

Cognito federation MAU:

```text
(8,000 MAU - 50 free) * $0.015 = $119.25 / month
```

Current AWS forecast をベースにする場合:

```text
$253.64 + $119.25 = $372.89 / month
$372.89 * 155 = 57,798 JPY / month
```

Terraform-based infra estimate をベースにする場合:

```text
$431.50 + $119.25 = $550.75 / month
$550.75 * 155 = 85,366 JPY / month
```

Budget range:

```text
Current usage basis: about 58,000 JPY / month
Conservative Terraform basis: about 85,000 JPY / month
Practical budget: 60,000 - 90,000 JPY / month
```

### Comparison

| Monthly users | Cognito federation cost | Current forecast basis | Terraform conservative basis | Practical budget |
|---:|---:|---:|---:|---:|
| 2,000 | `$29.25` / 約 `4,534 JPY` | `$282.89` / 約 `43,848 JPY` | `$460.75` / 約 `71,416 JPY` | `50,000 - 70,000 JPY` |
| 8,000 | `$119.25` / 約 `18,484 JPY` | `$372.89` / 約 `57,798 JPY` | `$550.75` / 約 `85,366 JPY` | `60,000 - 90,000 JPY` |
| 10,000 | `$149.25` / 約 `23,134 JPY` | `$402.89` / 約 `62,448 JPY` | `$580.75` / 約 `90,016 JPY` | `70,000 - 100,000 JPY` |

Interpretation:

- 2,000 users/month では、現実的には月 `5 - 7 万円` を見ておく。
- 8,000 users/month では、現実的には月 `6 - 9 万円` を見ておく。
- 10,000 users/month では、予算説明上は月 `7 - 10 万円` を見ておく。
- 実請求に最も近い値は AWS forecast だが、展開後の user growth と Cognito federation MAU がまだ反映されていない可能性がある。

## Notes On 500 Users / Lunch Peak

負荷試験では、500 users combined scenario が `serverless_max_capacity = 3` の dev 環境で成功した。

- `StartMatchmakingV2`: 500 / 500 success
- `SubscribeMyMatchmakingStatus`: 500 / 500 success
- Aurora CPU は一時的に 80% 台まで上がったが、処理後に低下した。

このため、現時点では Redis / Valkey を追加して ACU を 1 に下げるより、Aurora `max ACU = 3` で運用する方がコスト効率がよい。

理由:

- `max ACU = 3` は使った時間分だけ増える。
- 昼 2 時間 * 22 営業日で writer が 3 ACU まで上がっても、追加分は月 `$16.5` 程度。
- Redis / Valkey は常時稼働 cost と実装・運用 cost が追加される。

## Cost Reduction Candidates

| Candidate | Expected saving | Risk / note |
|---|---:|---|
| Python task size reduction | Medium | ML services の memory / CPU 実測が必要 |
| Go API desired count 2 -> 1 | High | 本番可用性が落ちるため非推奨 |
| Match worker scale-to-zero outside lunch | Low to medium | ECS scheduled scaling / worker startup delay 設計が必要 |
| Aurora max ACU 3 -> 2 | Low | 500 users combined の余裕が落ちるため非推奨 |
| Redis / Valkey 導入で Aurora read offload | Cost saving uncertain | 現時点ではコスト削減より安定化目的 |
| NAT Gateway を削減 | Medium | private subnet から外部 API / image pull / package access への影響が大きい |
| Cognito federation MAU の請求カテゴリ確認 | Potentially high | Perman OIDC が federation MAU として課金されるか要 Billing 確認 |

## Recommended Next Steps

1. AWS Cost Explorer で prod の実請求を service 別に確認する。
2. CloudWatch で ECS CPU / memory 実測を確認し、Python task の 2 vCPU / 4GB が妥当か見る。
3. Cognito の MAU 請求カテゴリを Billing で確認する。
4. Aurora ServerlessDatabaseCapacity の実測から、昼ピークの ACU-hour を更新する。
5. 1 週間運用後にこの doc の variable assumptions を実測値で置き換える。

## Pricing Sources

- AWS Price List API: Amazon ECS `https://pricing.us-east-1.amazonaws.com/offers/v1.0/aws/AmazonECS/current/ap-northeast-1/index.json`
- AWS Price List API: Amazon RDS `https://pricing.us-east-1.amazonaws.com/offers/v1.0/aws/AmazonRDS/current/ap-northeast-1/index.json`
- AWS Price List API: Amazon EC2 / NAT Gateway `https://pricing.us-east-1.amazonaws.com/offers/v1.0/aws/AmazonEC2/current/ap-northeast-1/index.json`
- AWS Price List API: Elastic Load Balancing `https://pricing.us-east-1.amazonaws.com/offers/v1.0/aws/AWSELB/current/ap-northeast-1/index.json`
- AWS Price List API: Amazon VPC Public IPv4 `https://pricing.us-east-1.amazonaws.com/offers/v1.0/aws/AmazonVPC/current/ap-northeast-1/index.json`
- AWS Price List API: CloudWatch `https://pricing.us-east-1.amazonaws.com/offers/v1.0/aws/AmazonCloudWatch/current/ap-northeast-1/index.json`
- AWS Price List API: Secrets Manager `https://pricing.us-east-1.amazonaws.com/offers/v1.0/aws/AWSSecretsManager/current/ap-northeast-1/index.json`
- AWS Price List API: ECR `https://pricing.us-east-1.amazonaws.com/offers/v1.0/aws/AmazonECR/current/ap-northeast-1/index.json`
- AWS WAF pricing: `https://aws.amazon.com/waf/pricing/`
- Amazon Cognito pricing: `https://aws.amazon.com/cognito/pricing/`
- Amazon CloudFront pricing: `https://aws.amazon.com/cloudfront/pricing/`
