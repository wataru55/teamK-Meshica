# Aurora Bastion Access

Aurora Serverless v2 は private subnet に配置し、ローカル PC からは Bastion EC2 を経由して SSH トンネルで接続します。

## Terraform で設定する値

`infra/env/dev/terraform.tfvars` などで次を設定します。

```hcl
enable_aurora_bastion   = true
bastion_key_name        = "your-ec2-keypair-name"
bastion_allowed_ssh_cidrs = ["203.0.113.10/32"]
```

- `bastion_key_name`: AWS 側で事前に作成済みの EC2 Key Pair 名
- `bastion_allowed_ssh_cidrs`: SSH を許可する送信元 IP。自宅や会社のグローバル IP を `/32` で指定する

## apply 後に確認する output

```bash
cd infra/env/dev
terraform output bastion_public_ip
terraform output aurora_cluster_endpoint
terraform output aurora_cluster_port
```

## SSH トンネル

```bash
ssh -i ~/.ssh/<your-key>.pem \
  -L 5432:$(terraform output -raw aurora_cluster_endpoint):$(terraform output -raw aurora_cluster_port) \
  ec2-user@$(terraform output -raw bastion_public_ip)
```

このセッションを開いたままにすると、ローカル `127.0.0.1:5432` が Aurora に転送されます。

## TablePlus 設定

- Host: `127.0.0.1`
- Port: `5432`
- User: `meshica_admin`
- Database: `app`
- Password: Secrets Manager の `terraform output -raw aurora_master_password_secret_name` で得られる secret から確認
- SSL mode: `require`

## 注意

- `bastion_allowed_ssh_cidrs` に `0.0.0.0/0` を入れない
- SSH トンネル用途なら Aurora を public access にしない
- ローカルの `5432` が埋まっている場合は `-L 15432:...` のように変更し、TablePlus 側も合わせる
