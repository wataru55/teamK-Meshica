# 2026-04-22 Aurora bastion access

## 目的

- Aurora Serverless v2 へローカル PC から SSH トンネル経由で安全に接続できる導線を追加する
- TablePlus などの GUI クライアントから Aurora を操作できるようにする

## 方針

- Aurora は private subnet のまま維持し、public access は付けない
- public subnet に Bastion EC2 を 1 台配置し、Elastic IP を付与する
- Bastion への SSH は明示した CIDR のみに限定する
- Aurora の Security Group は Bastion の Security Group からの PostgreSQL 接続だけを追加許可する
- Bastion は SSH トンネル用途を主目的とし、OS は SSM public parameter から取得する Amazon Linux 2023 を使う

## 編集範囲

- `infra/`
- `docs/exec-plans/active/`

## 完了条件

- `infra/env/dev` で Bastion を有効化できる
- Bastion の公開 IP / Aurora endpoint / SSH tunnel 用の出力が確認できる
- ローカルから `ssh -L` で Aurora に接続する手順が repo 内 docs に残る
