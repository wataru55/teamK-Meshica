# ml領域ガイド

この領域は、`Meshica` のマッチングロジック、評価、将来の推薦ロジック、および `backend -> ml` 契約の整理を担当します。

## 対象範囲

- マッチメイキング
- 特徴量、評価指標、fallback 方針
- 将来の推薦ロジック
- `backend` から受け取る入力契約と `backend` へ返す出力契約
- safety / bias の観点を含む docs 整備

## サブプロジェクト

- `match-maker/`: MVP のランダムマッチを扱う
- `destination-recommender/`: 行き先推薦の試作を扱う
- `docs/`: ml 領域共通の永続知識を置く

## ルール

- `backend` の undocumented な内部実装や undocumented field に依存しない
- 評価指標、前提条件、fallback、bias/safety の観点は docs に残す
- 単一領域タスクでは `ml/` 配下だけを編集する
- 対象サブプロジェクトに `AGENTS.md` や `ARCHITECTURE.md` が無ければ、最も近い `README.md` を読み、不整合を報告する

## まず読むもの

1. ルートの `AGENTS.md`（`../AGENTS.md`）
2. ルートの `ARCHITECTURE.md`（`../ARCHITECTURE.md`）
3. `docs/README.md`
4. `../docs/PRODUCT_SENSE.md`
5. `../docs/MVP_SCOPE.md`
6. 対象サブプロジェクトの `AGENTS.md` または `README.md`
7. 関連する execution plan
