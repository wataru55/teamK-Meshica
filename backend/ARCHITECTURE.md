# backend アーキテクチャ

この領域は、`Meshica` のサーバーサイド設計を担当します。

## Layer Order

業務ドメインコードは、次の順方向依存だけを許可します。

1. `types`
2. `config`
3. `repo`
4. `service`
5. `runtime`
6. `ui`

逆方向 import は禁止です。

## Infrastructure 境界

横断的な関心事は `backend/src/infrastructure/` から入れます。

例:

- database clients
- HTTP clients
- logging
- metrics
- tracing
- cache
- queue
- LLM SDKs

## MVP で backend が担うこと

- ログイン API
- セッション発行と失効
- ランダムマッチ作成
- マッチ成立後のチャットルーム生成
- メッセージ保存と取得

## 想定構成

```text
backend/
  AGENTS.md
  ARCHITECTURE.md
  docs/
  src/
    domains/
    infrastructure/
```
