# NAT Gateway Operations

`infra/env/common` の VPC module は、NAT Gateway を `per_az` と `single` で切り替えられます。

- `per_az`: public subnet がある各 AZ に NAT Gateway を作成する
- `single`: 1 つの AZ にだけ NAT Gateway を作成し、全 private subnet がその NAT を使う

## 関連ファイル

- `infra/env/common/main.tf`
- `infra/modules/vpc/variables.tf`
- `infra/modules/vpc/nat_gateway.tf`
- `infra/modules/vpc/route_table.tf`

## 現在の設定

`infra/env/common/main.tf` で `nat_gateway_mode = "single"` を指定すると、`common` の NAT は 1 台になります。

```hcl
module "vpc" {
  # ...
  nat_gateway_mode = "single"
}
```

`single` で利用する NAT の AZ は、`primary_nat_gateway_az` を指定しない場合、public subnet の AZ をソートした先頭を使います。

この repo の `ap-northeast-1` 想定では、現状の subnet 定義だと `ap-northeast-1a` 側の NAT が残り、もう片方の NAT が削除される想定です。

## 1 台にする手順

1. `infra/env/common/main.tf` で `nat_gateway_mode = "single"` を指定する
2. `infra/env/common` で plan を確認する
3. NAT と private route の差分を確認して apply する

```bash
cd infra/env/common
terraform init
terraform plan
terraform apply
```

plan では概ね次の差分になります。

- 既存 NAT のうち 1 台が残る
- もう 1 台の NAT Gateway が削除される
- その NAT 用の EIP が削除される
- 片側 AZ の private route が、残る NAT を向くように更新される

## 2 台に戻す手順

1. `infra/env/common/main.tf` で `nat_gateway_mode = "per_az"` に戻す
2. `infra/env/common` で plan を確認する
3. 2 台目の NAT 追加と private route の戻しを確認して apply する

```bash
cd infra/env/common
terraform init
terraform plan
terraform apply
```

期待する差分は次です。

- 既存 NAT 1 台はそのまま残る
- 追加の NAT Gateway 1 台が新規作成される
- その NAT 用の EIP が新規作成される
- 該当 AZ の private route が、新しい NAT を向くように更新される

## `dev` への影響

`infra/env/dev` は `common` の remote state から `vpc_id` と subnet IDs を参照しています。NAT Gateway 自体の台数は `dev` state の入力ではありません。

そのため、NAT 台数の切替で Terraform コマンドを打つのは `infra/env/common` だけで十分です。

ただし実際の通信経路は `common` の NAT に依存するため、apply 後は `dev` 上の outbound 通信を確認してください。

- ECS タスクの image pull
- CloudWatch Logs 送信
- Secrets Manager / SSM への到達
- アプリから外部 API への到達

## 補足

- `single` モードでは private subnet の outbound が 1 台の NAT に集約される
- `single` モードでは cross-AZ 通信が発生する
- `single` モードでは NAT がある AZ に障害が出ると private subnet の outbound が止まる
