# ARCHITECTURE.md

このリポジトリは、AI が読みやすい 3 領域構成を前提にしています。

- `mobile/`
- `backend/`
- `ml/`

厳密なレイヤールールは、現在は主に `backend` の業務ドメイン実装に適用する想定です。

## 領域モデル

```text
.
├── mobile/
├── backend/
└── ml/
```

### `mobile/`

- 画面、ナビゲーション、ローカル状態、通知、クライアント観測を担当する
- `backend` の契約には依存してよいが、内部実装には依存しない
- 実装前に重要なユーザージャーニーと画面状態を docs に残す

### `backend/`

- API、認証、セッション、業務ルール、永続化、外部連携を担当する
- `mobile` と `ml` に対して安定した契約を公開する
- 以下のバックエンド用レイヤールールに従う

### `ml/`

- マッチングロジック、評価、特徴量、将来の推薦ロジックを担当する
- `backend` の undocumented な内部実装に依存しない
- 評価指標、前提条件、fallback 方針を docs に残す
- `ml/` は複数のサブプロジェクトを持てる。領域直下に入口文書が無ければ、対象サブプロジェクト配下の最も近い `AGENTS.md` / `ARCHITECTURE.md` / `docs/README.md` を読み、不整合を報告する

## Backend Layer Order

業務ドメインコードは、次の順方向依存だけを許可します。

1. `types`
2. `config`
3. `repo`
4. `service`
5. `runtime`
6. `ui`

解釈:

- `types` は `types` のみ import 可
- `config` は `types` と `config` を import 可
- `repo` は `types`、`config`、`repo` を import 可
- `service` は `types`、`config`、`repo`、`service` を import 可
- `runtime` は `types`、`config`、`repo`、`service`、`runtime` を import 可
- `ui` は上位すべてを import 可

逆方向 import は禁止です。

## 想定する backend ディレクトリ形

```text
backend/
  src/
    domains/
      <domain>/
        types/
        config/
        repo/
        service/
        runtime/
        ui/
    infrastructure/
      logging/
      database/
      cache/
      llm/
```

## Infrastructure 境界

横断的なインフラ関心事は、infrastructure モジュールを経由して入れる想定です。

例:

- database clients
- HTTP clients
- logging
- metrics
- tracing
- cache clients
- queue clients
- LLM SDKs
- feature flag SDKs

ルール:

- 横断ライブラリの直接 import は infrastructure 側に寄せる
- ドメインコードは vendor SDK ではなく infrastructure-owned な interface や adapter を参照する
- 同じ外部ライブラリが複数の非 infrastructure ファイルで直接使われる場合は、原則アーキテクチャ違反として扱う

## 機械的検証

現在のリポジトリルール検証は次で実行します。

```bash
python3 scripts/lint_repo_rules.py
```
