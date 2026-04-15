# ml アーキテクチャ

この領域は、`Meshica` のマッチング知能と推薦ロジックの設計を担当します。

## 主な責務

- ランダムマッチを含む baseline ロジック
- recommendation / ranking ロジック
- feature 定義
- dataset 契約
- offline 評価
- serving の input / output 契約

## 境界ルール

- まずは説明可能な baseline から始める
- backend の undocumented な内部フィールドに依存しない
- 評価指標と fallback 方針を docs に残す
- offline 実験と serving 契約を分けて考える

## MVP での位置づけ

- 現段階のマッチメイキングは完全ランダムでよい
- ただし、将来の高度化を見越した input / output と評価観点は `ml/docs/` に残す

## 想定構成

```text
ml/
  AGENTS.md
  ARCHITECTURE.md
  docs/
  src/
```
