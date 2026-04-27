# Meshica: 目的地レコメンドエージェント

Meshicaの目的地レコメンドエージェントは、`party_id`を受け取り、そのPARTYに属するユーザーに最適な目的地（飲食店）をレコメンドするエージェントです。

LLMを使用することで、ユーザーの特性を包括的に考慮した目的地をレコメンドすることが可能です。
また、Google Maps APIのNearby Search APIを使用することにより、ユーザーの口コミや評価を考慮した目的地をレコメンドすることが可能です。

## 使い方

makeコマンドを使用することで簡単に開発を行うことができます。

```bash
make install  # 必要なパッケージをインストール
make dev  # 開発サーバーを起動
make dev-call  # 開発サーバーにリクエストを送信する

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
```

デフォルトでは、データベースの代わりにダミーのデータを使用します。

本番環境では、`sqlalchemy` を指定してください。

```makefile
USER_REPOSITORY_PROVIDER=sqlalchemy
```
