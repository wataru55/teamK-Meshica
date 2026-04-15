# マッチメイキングMVPテンプレート

この文書は、ml 観点でマッチメイキング MVP を定義するためのテンプレートです。

## 1. このタスクの目的

- 例: MVP では完全ランダムで進めつつ、将来の推薦高度化に必要な前提を整理する

## 2. 今回の担当領域

- `ml`

## 3. 今回編集してよい範囲

- `ml/` 配下のみ

## 4. 参照する共通 docs

- `../AGENTS.md`
- `../ARCHITECTURE.md`
- `../../docs/MVP_SCOPE.md`
- `../../docs/product-specs/mvp-core-flows.md`

## 5. 今回扱う機能範囲

- ランダムマッチの仕様整理
- 将来の推薦高度化に向けた input / output の整理
- 評価指標の定義

## 6. MVP の前提

- 現在の matching ロジック:
- 将来追加したい要素:
- 今回は扱わない要素:

## 7. backend との依存

- backend から受け取りたい入力:
- backend に返したい出力:
- 未確定事項:

## 8. 評価観点

- 成立率:
- 偏り:
- 説明可能性:

## 9. 今回やらないこと

- 例: learned ranking
- 例: 話題生成
- 例: 店候補推薦

## 10. Codex に渡すプロンプト草案

```text
今回は ml タスクです。
編集可能なのは ml/ 配下のみです。

前提:
- マッチメイキングの MVP は完全ランダムです
- 仕様は ml/docs/matchmaking-mvp.md と docs/MVP_SCOPE.md を正としてください
- backend と mobile は別担当です

やってほしいこと:
1. ml/docs/matchmaking-mvp.md を必要に応じて更新する
2. ml/src/ に必要な設計または実装骨格を追加する
3. backend への依存があれば ml/docs/ に記録する
4. backend/ と mobile/ は編集しない
```
