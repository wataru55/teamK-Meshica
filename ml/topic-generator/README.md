# Meshica: トピックジェネレーター

Meshicaのトピックジェネレーターは、party ID を受け取り、参加者のプロフィール文をDBから取得して、その内容から複数のトピック（話題）を生成するエージェントです。

LLMを使用することで、プロフィール文の情報を考慮した柔軟なトピックを生成することが可能です。

## 使い方

makeコマンドを使用することで簡単に開発を行うことができます。

```bash
make install  # 必要なパッケージをインストール
make dev  # 開発サーバーを起動

make format  # フォーマッター
make lint  # リンター
make check  # 型チェック
make test  # 全テスト
make test-unit  # unit テスト
make test-e2e  # e2e テスト

make docker-build  # イメージをビルド
make docker-run  # コンテナを起動
TOPIC_COUNT=3 make docker-call  # コンテナにリクエストを送信
make docker-logs  # コンテナのログを表示
make docker-stop  # コンテナを停止
make push  # イメージをプッシュ
```

`.env` ファイルを作成するなどの方法で環境変数を設定してください。

```.env
AWS_REGION=ap-northeast-1
PROJECT_ID=meshica
REPOSITORY_NAME=topic-generator
ANTHROPIC_API_KEY=your-anthropic-api-key
DB_HOST=...
DB_PORT=...
DB_USER=...
DB_PASSWORD=...
DB_NAME=...
DB_SSLMODE=disable
GRPC_PORT=50053
USER_REPOSITORY_PROVIDER=sqlalchemy
LLM_PROVIDER=anthropic
LLM_MODEL_NAME=claude-3-5-sonnet-latest
LLM_MAX_TOKENS=512
LLM_TIMEOUT_SECONDS=30
```

`make docker-run` は `../../backend/.env.local` と `ml/topic-generator/.env` を読み込みます。
ローカルの `docker-compose.yaml` で起動した PostgreSQL に接続する場合、デフォルトでは `<repo名>_meshica-network` に参加します。
`DB_HOST` が `127.0.0.1` または `localhost` の場合、Docker 実行時は `postgres` に変換します。
別の DB に接続する場合は `DB_HOST` などの DB 環境変数を上書きしてください。

## OpenTelemetryへの対応

OpenTelemetryを使用することで、トレースやロギングを行うことができます。[詳細](https://docs.aws.amazon.com/ja_jp/AmazonCloudWatch/latest/monitoring/CloudWatch-OTLP-UsingADOT.html)
使用するには、必要な環境変数を設定した上で、`opentelemetry-instrument`を実行コマンドに付与してください。

```.env
OTEL_PYTHON_DISTRO=aws_distro
OTEL_PYTHON_CONFIGURATOR=aws_configurator
OTEL_EXPORTER_OTLP_TRACES_ENDPOINT="https://xray.ap-northeast-1.amazonaws.com/v1/traces"
OTEL_TRACES_EXPORTER=otlp
OTEL_EXPORTER_OTLP_TRACES_PROTOCOL=http/protobuf
OTEL_RESOURCE_ATTRIBUTES="service.name=topic-generator,deployment.environment=dev"
OTEL_PYTHON_LOGGING_AUTO_INSTRUMENTATION_ENABLED=true
OTEL_EXPORTER_OTLP_LOGS_ENDPOINT="https://logs.ap-northeast-1.amazonaws.com/v1/logs"
OTEL_EXPORTER_OTLP_LOGS_HEADERS="x-aws-log-group=MyLogGroup,x-aws-log-stream=default"
OTEL_LOGS_EXPORTER=otlp
OTEL_EXPORTER_OTLP_LOGS_PROTOCOL=http/protobuf
```
