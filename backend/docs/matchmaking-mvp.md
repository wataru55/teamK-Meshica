# マッチメイキングMVPテンプレート

この文書は、backend 観点でマッチメイキング MVP を定義するためのテンプレートです。

## 1. このタスクの目的

- 例: 参加ユーザーからランダムにグループを生成する backend フローを定義する

## 2. 今回の担当領域

- `backend`

## 3. 今回編集してよい範囲

- `backend/` 配下のみ

## 4. 参照する共通 docs

- `../AGENTS.md`
- `../ARCHITECTURE.md`
- `../../docs/MVP_SCOPE.md`
- `../../docs/product-specs/mvp-core-flows.md`

## 5. 今回扱う機能範囲

- 参加受付
- 対象ユーザーの確定
- ランダムグループ作成
- マッチ成立後の後続処理

## 6. 入力と出力

- 入力:
- 出力:
- エラー時の挙動:

## 7. 他領域との依存

- mobile への影響:
- ml への影響:
- 未確定事項:

## 8. 今回やらないこと

- 例: 推薦スコアリング
- 例: 複雑な公平性最適化

## 9. Codex に渡すプロンプト草案

```text
今回は backend タスクです。
編集可能なのは backend/ 配下のみです。

前提:
- マッチメイキングの MVP は完全ランダムです
- 仕様は backend/docs/matchmaking-mvp.md と docs/MVP_SCOPE.md を正としてください
- mobile と ml は別担当です

やってほしいこと:
1. backend/docs/matchmaking-mvp.md を必要に応じて更新する
2. backend/src/ に必要な設計または実装骨格を追加する
3. 他領域への依存があれば backend/docs/ に記録する
4. mobile/ と ml/ は編集しない
```
