# Meshica: 目的地レコメンドエージェント

Meshicaの目的地レコメンドエージェントは、`party_id`を受け取り、そのPARTYに属するユーザーに最適な目的地（飲食店）をレコメンドするエージェントです。

LLMを使用することで、ユーザーの特性を包括的に考慮した目的地をレコメンドすることが可能です。
また、Google Maps APIのNearby Search APIを使用することにより、ユーザーの口コミや評価を考慮した目的地をレコメンドすることが可能です。

## 使い方

makeコマンドを使用することで簡単に開発を行うことができます。

```bash
make install  # 必要なパッケージをインストール
make dev  # 開発サーバーを起動

make format  # フォーマッター
make lint  # リンター
make check  # 型チェック
make test  # テスト

make docker-build  # イメージをビルド
make docker-run  # コンテナを起動
make docker-call  # コンテナにリクエストを送信
make docker-logs  # コンテナのログを表示
make docker-stop  # コンテナを停止
make push  # イメージをプッシュ
```

`.env` ファイルを作成するなどの方法で環境変数を設定してください。

```.env
AWS_REGION=ap-northeast-1
PROJECT_ID=meshica
REPOSITORY_NAME=destination-recommender
GOOGLE_MAPS_API_KEY=your-google-maps-api-key
ANTHROPIC_API_KEY=your-anthropic-api-key
DB_HOST=...
DB_PORT=...
DB_USER=...
DB_PASSWORD=...
DB_NAME=...
DB_SSLMODE=disable
```

ユーザー取得には SQLAlchemy 経由のデータベース接続を使用します。

```makefile
USER_REPOSITORY_PROVIDER=sqlalchemy
```

`make docker-run` は `../../backend/.env.local` と `ml/destination-recommender/.env` を読み込みます。
ローカルの `docker-compose.yaml` で起動した PostgreSQL に接続する場合、デフォルトでは `<repo名>_meshica-network` に参加します。
`DB_HOST` が `127.0.0.1` または `localhost` の場合、Docker 実行時は `postgres` に変換します。
別の DB に接続する場合は `DB_HOST` などの DB 環境変数を上書きしてください。

<!-- CI baseline: develop の ty check 結果を可視化するための throwaway 変更（merge しない） -->

