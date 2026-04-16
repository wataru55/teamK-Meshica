# Meshica AI駆動開発リポジトリ

このリポジトリは、`Meshica` を AI エージェントと一緒に開発するためのドキュメント中心ワークスペースです。

`Meshica` は、サイバーエージェント社員、とくに新入社員の部署横断・職種横断のつながりを、ランチを起点に自然に広げるための社内向けプロダクトです。

## このリポジトリの目的

- プロダクト知識をリポジトリ内に残す
- AI が担当領域を迷わず判断できるようにする
- `mobile`、`backend`、`ml` の将来実装を、会話履歴ではなくファイル構造から理解できるようにする
- アーキテクチャ、品質、セキュリティ、運用ルールをバージョン管理する

## 現在のトップレベル構成

```text
.
├── .rulesync/
│   └── rules/
│       └── overview.md
├── AGENTS.md
├── CLAUDE.md
├── GEMINI.md
├── ARCHITECTURE.md
├── README.md
├── mobile/
│   ├── AGENTS.md
│   ├── ARCHITECTURE.md
│   ├── docs/
│   └── src/
├── backend/
│   ├── AGENTS.md
│   ├── ARCHITECTURE.md
│   ├── docs/
│   └── src/
├── ml/
│   ├── AGENTS.md
│   ├── ARCHITECTURE.md
│   ├── docs/
│   └── src/
├── docs/
└── scripts/
```

## 領域ごとの役割

- `mobile/`: ユーザー体験、画面遷移、表示状態、通知、チャット導線などのクライアント体験を扱う
- `backend/`: API、認証、セッション、マッチ作成、チャットルーム作成、永続化、外部連携を扱う
- `ml/`: マッチングロジック、評価指標、将来の推薦ロジック、モデル入出力契約を扱う

各領域はそれぞれ `AGENTS.md`、`ARCHITECTURE.md`、`docs/`、`src/` を持ちます。AI は最初に利用中のルート AI 入口文書を読み、その後で対象領域のローカル文書を読んで作業を開始します。標準の入口は `AGENTS.md` で、Claude は `CLAUDE.md`、Gemini は `GEMINI.md` を使います。これらの内容の管理上の正本は `.rulesync/rules/overview.md` です。

## MVP 機能

現在の MVP は次の 3 機能を対象にします。

- ログイン
- マッチメイキング
  現段階では完全ランダムでよい
- チャット機能

## まず読むもの

1. 利用中のルート AI 入口文書（標準: `AGENTS.md` / Claude: `CLAUDE.md` / Gemini: `GEMINI.md`）
2. `ARCHITECTURE.md`
3. `docs/design-docs/index.md`
4. `docs/PRODUCT_SENSE.md`
5. `docs/MVP_SCOPE.md`
6. `docs/WORKFLOW.md`
7. `docs/STATUS.md`
8. `docs/product-specs/index.md`
9. `docs/PLANS.md`
10. `docs/QUALITY_SCORE.md`
11. `docs/RELIABILITY.md`
12. `docs/SECURITY.md`

## 運用ルール

- 大きめの変更を始める前に、`docs/exec-plans/active/` に計画を書くか更新する
- 永続的な知識は markdown でリポジトリに残す
- リポジトリ構造とドキュメントの説明がずれたら、必ずその場で修正する
- スタックや契約を暗黙に決めない。決定したら docs に残す

## この環境の使い方

### 1. タスクの担当領域を決める

- UI、画面、導線なら `mobile`
- API、認証、永続化、チャットルーム生成なら `backend`
- マッチングロジックや将来の推薦なら `ml`

### 2. Codex に渡す前に docs を確認する

- 共有仕様: `docs/MVP_SCOPE.md`
- 現在の進捗: `docs/STATUS.md`
- 機能仕様: `docs/product-specs/`
- 進行中の計画: `docs/exec-plans/active/`

### 3. まず人がテンプレートを埋める

マッチメイキングのような機能を始めるときは、いきなり実装依頼を投げず、担当領域のテンプレートを先に埋めます。

- `mobile` を担当するなら `mobile/docs/matchmaking-mvp.md`
- `backend` を担当するなら `backend/docs/matchmaking-mvp.md`
- `ml` を担当するなら `ml/docs/matchmaking-mvp.md`

最低限、人が埋めるべき項目:

- 今回の目的
- 今回の担当領域
- 今回編集してよい範囲
- 今回扱う機能範囲
- 他領域への依存
- 今回やらないこと

このテンプレートを埋めることで、Codex に渡す前に task boundary と前提が固まります。

### 4. Codex への依頼文で明示する

- 今回の担当領域
- 編集してよいディレクトリ
- 対象機能
- 依存先があれば docs に残すこと

例:

```text
今回は ml タスクです。
編集可能なのは ml/ 配下のみです。
MVP のランダムマッチメイキング仕様を前提に、ml/docs/ と ml/src/ の初期設計を進めてください。
backend や mobile の変更が必要なら、ml/docs/ に依存関係として記録してください。
```

### 5. 大きい変更なら計画を書く

- `docs/exec-plans/active/` に計画を追加する
- 小さい変更でも、判断理由は docs に残す

### 6. 作業後に確認する

- 変更内容が docs に反映されているか
- 他領域への依存が明記されているか
- 必要なら `python3 scripts/lint_repo_rules.py` を実行する

## Wiki

プロダクトの全体像・仕様・方向性は [GitHub Wiki](https://github.com/CARookiesTraining2026/fresh26-team-k/wiki) で管理しています。

- Wiki は `wiki/` サブモジュールとしてリポジトリに含まれています
- プロダクト意図や仕様に迷ったら、まず `wiki/` を参照してください
- Wiki の最新内容を取得するには:

```bash
git submodule update --remote wiki
```

## Proto からコード自動生成する

Go と Flutter の間で使う API 契約は `proto/` に置き、生成はリポジトリルートから `make gen` で行います。

### 初回セットアップ

1. `mise` をインストールする

```bash
brew install mise
```

2. `buf` をインストールする

```bash
brew install bufbuild/buf/buf
```

3. Go 側の generator をインストールする

```bash
go install google.golang.org/protobuf/cmd/protoc-gen-go@latest
go install connectrpc.com/connect/cmd/protoc-gen-connect-go@latest
```

`protoc-gen-dart` はローカルインストール不要です。Dart 側は Buf の remote plugin を使います。

### 生成手順

1. `proto/` 配下の `.proto` を編集する
2. リポジトリルートで次を実行する

```bash
make gen
```

このコマンドは次をまとめて実行します。

- `mobile/` 配下の `mise install`
- `mobile/` 配下の `flutter pub get`
- `buf generate proto --template buf.gen.yaml`

### 生成先

- Go の生成コード: `backend/gen`
- Flutter の生成コード: `mobile/lib/gen`

たとえば `proto/hello/v1/hello.proto` を更新すると、Go 側には `*.pb.go` と `*.connect.go`、Flutter 側には `*.pb.dart` と `*.connect.client.dart` が生成されます。

## 検証

リポジトリルールの検証:

```bash
python3 scripts/lint_repo_rules.py
```

Git hooks のセットアップ:

```bash
bash scripts/install_git_hooks.sh
```
