# マッチメイキング MVP（mobile 観点）

mobile 観点でマッチメイキング MVP を定義するドキュメントです。
共通テンプレートは `../reference/feature_template.md` を参照してください。

## 1. このタスクの目的

- ユーザーが迷わずマッチ参加できる導線を作る
- マッチ成立 / 未成立 / 待機中の状態を明示する

## 2. 今回の担当領域

- `mobile`

## 3. 今回編集してよい範囲

- `mobile/` 配下のみ
- backend / ml への要求は `mobile/docs/` に記録する

## 4. 参照する共通 docs

- `../../AGENTS.md`
- `../../ARCHITECTURE.md`
- `../../../docs/MVP_SCOPE.md`
- `../../../docs/product-specs/mvp-core-flows.md`

## 5. 今回扱う機能範囲

- 参加導線
- 待機状態
- マッチ結果表示（成立 / 未成立）

## 6. 画面・状態

- 対象画面:
  - `lib/pages/home_page.dart`: マッチ参加の入口
  - `lib/pages/matchmaking_page.dart`: マッチ待機中の表示
  - マッチ結果画面: TODO
- loading 状態:
  - `matchmaking_page.dart` を waiting state の正とする
  - 画面上部に検索中ヒーロー、その下に「Searching...」と待機メッセージを表示する
  - 中央には自分のプロフィール画像を置き、周囲 5 スロットは参加メンバー待機中のプレースホルダーとして表示する
  - 画面下部の `キャンセル` から待機状態を離脱できるようにする
- empty 状態: TODO
- failure 状態: TODO
- success 状態: TODO

## 7. backend への依存

- 必要な API: TODO
- 必要な response: TODO
- 未確定事項: TODO

## 8. 今回やらないこと

- 推薦理由の表示
- 詳細な最適化 UI
- マッチング精度の調整（ml 担当）

## 9. エージェントに渡す指示の骨子

```text
前提:
- マッチメイキングの MVP は完全ランダムです
- 仕様は mobile/docs/design-doc/matchmaking-mvp.md と docs/MVP_SCOPE.md を正とする
- backend と ml は別担当

やってほしいこと:
1. mobile/docs/design-doc/matchmaking-mvp.md を必要に応じて更新する
2. mobile/lib/ に必要な画面設計または実装骨格を追加する
3. backend への依存があれば mobile/docs/ に記録する
4. backend/ と ml/ は編集しない
```
