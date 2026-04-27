# ローカルサイドカー → AWS 接続の仕組み

対象ファイル:
- `src/docker-compose.yml`
- `src/otel-agent-config.yaml`

---

## 全体構成

```
[ Go App コンテナ ]
  OTLP gRPC (port 4317)
        ↓
[ AWS OTel Collector コンテナ ]  ← サイドカー
  receivers → processors → exporters
        ↓                   ↓
  [ AWS X-Ray ]      [ CloudWatch (EMF) ]
  (トレース)          (メトリクス)
```

ローカルでありながら AWS バックエンドに直接送れているのは、  
Collector コンテナが **ホストの `~/.aws` 認証情報をマウント**して AWS SDK として振る舞うから。

---

## docker-compose.yml 詳解

### Go App → Collector の接続設定

```yaml
# go-app サービス
environment:
  - OTEL_EXPORTER_OTLP_ENDPOINT=aws-ot-collector:4317
```

`aws-ot-collector` は docker-compose のサービス名。  
Docker の内部 DNS で自動解決されるため、Go App は `aws-ot-collector:4317` に向けて gRPC を投げるだけでよい。  
`otel.go` の `OTEL_EXPORTER_OTLP_ENDPOINT` 環境変数がここに対応する。

### Collector → AWS の認証

```yaml
# aws-ot-collector サービス
environment:
  - AWS_REGION=ap-northeast-1
  - AWS_PROFILE=learn              # ← ~/.aws/credentials の [learn] プロファイルを使用
volumes:
  - ~/.aws:/home/aoc/.aws:ro       # ← ホストの AWS 認証情報をコンテナに読み込み専用でマウント
```

**ポイント**
- `~/.aws` をマウントすることで、Collector は `aws configure` 済みのローカル認証情報をそのまま使える
- `AWS_PROFILE=learn` で使用するプロファイルを指定（`[learn]` セクションの credentials が使われる）
- `:ro` = read-only マウント（コンテナが credentials を書き換えられないようにするセキュリティ設定）
- Collector が X-Ray / CloudWatch への書き込み権限を持つ IAM ロール/ユーザーであることが前提

### ポートマッピング

```yaml
ports:
  - "4317:4317"   # OTLP gRPC  — Go App からのスパン・メトリクス受信
  - "4318:4318"   # OTLP HTTP  — HTTP 経由でも受信可能（今回は未使用）
  - "13133:13133" # health_check — curl http://localhost:13133 で Collector の死活確認
  - "1777:1777"   # pprof      — Collector 自身のプロファイリング
```

---

## otel-agent-config.yaml 詳解

AWS OTel Collector のパイプライン設定。構造は `receivers → processors → exporters` の一方通行。

### receivers — テレメトリの入口

```yaml
receivers:
  otlp:
    protocols:
      grpc:
        endpoint: 0.0.0.0:4317   # Go App からのトレース・メトリクスを受け取る
      http:
        endpoint: 0.0.0.0:4318
```

`0.0.0.0` = コンテナ内の全 NIC で待ち受ける。docker-compose のネットワーク内からのリクエストを受け付ける。

### processors — 送信前の加工

```yaml
processors:
  batch:
    timeout: 1s          # 最大1秒待ってからまとめて送信
    send_batch_size: 1024 # または1024件溜まったら送信
```

個々のスパンをそのまま AWS に投げると API コールが爆発する。  
Batcher がバッファリングすることで AWS API への呼び出し回数を削減し、コストとレイテンシを最適化する。

### exporters — AWS バックエンドへの送信

#### awsxray（トレース送信先）

```yaml
awsxray:
  region: 'ap-northeast-1'
```

OTel のスパンを **AWS X-Ray のセグメント形式**に変換して送信する。  
AWS コンソールの「X-Ray トレース」でウォーターフォール表示が確認できる。

#### awsemf（メトリクス送信先）

```yaml
awsemf:
  region: 'ap-northeast-1'
  namespace: 'GoOtelDemo'                    # CloudWatch の名前空間
  log_group_name: '/aws/otel/GoOtelDemo'    # CloudWatch Logs のロググループ名
  dimension_rollup_option: 'NoDimensionRollup'
```

**EMF (Embedded Metric Format)** = メトリクスを CloudWatch Logs に JSON として書き込み、CloudWatch が自動的にメトリクスとして集計する仕組み。  
`otelsql.RegisterDBStatsMetrics()` で収集した DB コネクションプール統計などがここに流れる。

`NoDimensionRollup` = ディメンションの自動ロールアップをしない。余計な CloudWatch メトリクスが増えるのを防ぐ。

#### debug（コンソール出力）

```yaml
debug:
  verbosity: detailed
```

Collector コンテナのログに全テレメトリデータを出力する。  
`docker compose logs aws-ot-collector` で受信内容をリアルタイム確認できる。  
**本番では削除またはレベルを `basic` に下げる**（ログ量が膨大になる）。

### pipelines — receiver/processor/exporter の接続定義

```yaml
service:
  pipelines:
    traces:
      receivers: [otlp]
      processors: [batch]
      exporters: [awsxray, debug]   # トレース → X-Ray + コンソール
    metrics:
      receivers: [otlp]
      processors: [batch]
      exporters: [awsemf, debug]    # メトリクス → CloudWatch + コンソール
```

トレースとメトリクスで送信先を分けている。同じ receiver/processor を共有しつつ、exporter だけ変えられる柔軟な設計。

---

## データフローまとめ

```
Go App (otel.go で InitOTel)
  │  OTLP gRPC
  │  スパン・メトリクスを sdk 内でバッファリング
  ↓
AWS OTel Collector (aws-ot-collector:4317)
  │  受信 (otlp receiver)
  │  バッチ処理 (batch processor)
  ├─→ AWS X-Ray (awsxray exporter)    ← トレース
  └─→ CloudWatch Logs/Metrics (awsemf exporter) ← メトリクス
        └─→ CloudWatch Metrics に自動集計
```

---

## ローカルで確認する方法

```bash
# Collector が AWS に接続できているか
curl http://localhost:13133        # {"status":"Server available","upSince":...}

# 受信データをリアルタイム確認
docker compose logs -f aws-ot-collector

# X-Ray でトレースを確認
# AWS コンソール → X-Ray → トレース → サービス名: GoOtelDemoService

# CloudWatch でメトリクスを確認
# AWS コンソール → CloudWatch → メトリクス → カスタム名前空間 → GoOtelDemo
```

---

## 別プロジェクトへの転用時の変更箇所

| 変更箇所 | 場所 | 内容 |
|---------|------|------|
| AWS プロファイル名 | `docker-compose.yml` の `AWS_PROFILE` | 使用する credentials プロファイルに変更 |
| リージョン | `docker-compose.yml` の `AWS_REGION` / `otel-agent-config.yaml` の `region` | 対象リージョンに変更（2箇所） |
| CloudWatch 名前空間 | `otel-agent-config.yaml` の `awsemf.namespace` | プロジェクト名に変更 |
| CloudWatch ロググループ | `otel-agent-config.yaml` の `awsemf.log_group_name` | プロジェクト名に変更 |
| サービス名 | `docker-compose.yml` の `OTEL_SERVICE_NAME` | プロジェクト名に変更 |
| debug exporter | `otel-agent-config.yaml` | 本番では削除 |
