# マッチメイキングMVPテンプレート

この文書は、mobile 観点でマッチメイキング MVP を定義するためのテンプレートです。

## 1. このタスクの目的

- 例: ユーザーが迷わずマッチ参加できる導線を作る

## 2. 今回の担当領域

- `mobile`

## 3. 今回編集してよい範囲

- `mobile/` 配下のみ

## 4. 参照する共通 docs

- `../AGENTS.md`
- `../ARCHITECTURE.md`
- `../../docs/MVP_SCOPE.md`
- `../../docs/product-specs/mvp-core-flows.md`

## 5. 今回扱う機能範囲

- 参加導線
- 待機状態
- マッチ結果表示

## 6. 画面・状態

- 対象画面:
- loading 状態:
- empty 状態:
- failure 状態:
- success 状態:

## 7. backend への依存

- 必要な API:
- 必要な response:
- 未確定事項:

## 8. 今回やらないこと

- 例: 推薦理由の表示
- 例: 詳細な最適化UI

## 9. Codex に渡すプロンプト草案

```text
今回は mobile タスクです。
編集可能なのは mobile/ 配下のみです。

前提:
- マッチメイキングの MVP は完全ランダムです
- 仕様は mobile/docs/matchmaking-mvp.md と docs/MVP_SCOPE.md を正としてください
- backend と ml は別担当です

やってほしいこと:
1. mobile/docs/matchmaking-mvp.md を必要に応じて更新する
2. mobile/src/ に必要な画面設計または実装骨格を追加する
3. backend への依存があれば mobile/docs/ に記録する
4. backend/ と ml/ は編集しない
```
