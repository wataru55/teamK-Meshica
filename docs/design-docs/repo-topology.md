# リポジトリ構成

このリポジトリは、AI が担当境界を明確に理解できるように、3 つのトップレベル領域に分割しています。

## 構成

```text
mobile/
  AGENTS.md
  ARCHITECTURE.md
  docs/
  src/
backend/
  AGENTS.md
  ARCHITECTURE.md
  docs/
  src/
ml/
  AGENTS.md
  ARCHITECTURE.md
  docs/
  src/
```

## なぜこの分割にするのか

- `mobile` と `backend` は変更速度も関心事も異なる
- `ml` は実験、評価、推薦ロジックという別種の成果物を持つ
- AI は担当境界が構造として表現されているほど安定して動く

## 領域ごとの責務

### `mobile`

- アプリ体験
- 画面定義
- ナビゲーション
- UI 状態と edge state
- 観測イベントとクライアント側の見える化
- 画面やジャーニーに関するローカル docs

### `backend`

- API 契約
- ドメインロジック
- 認証認可
- 永続化と外部連携のオーケストレーション
- provider 境界
- API やドメイン契約に関するローカル docs

### `ml`

- ランダムマッチを含む将来のマッチングロジック
- feature 定義
- dataset 契約
- offline 評価
- online 推論の前提
- 評価や入出力に関するローカル docs

## 共有ドキュメントルール

ある変更が複数領域に影響する場合は、まず `docs/` に共有契約を書くか、既存文書を更新します。

例:

- `mobile` と `backend` の request / response 契約
- `backend` と `ml` の feature payload 契約
- ログイン、マッチ、チャットをまたぐ品質・信頼性・セキュリティ要件

## ルート入口文書

ルートの AI 入口文書は標準では `AGENTS.md` を使います。Claude は `CLAUDE.md`、Gemini は `GEMINI.md` を使います。これらの内容の管理上の正本は `.rulesync/rules/overview.md` です。

## エージェントの基本フロー

1. 利用中のルート AI 入口文書を読む（標準: `AGENTS.md` / Claude: `CLAUDE.md` / Gemini: `GEMINI.md`）
2. 共有 docs を読む
3. 対象領域の `AGENTS.md` を読む
4. 複数領域にまたがる前提があれば共有 docs を更新する
