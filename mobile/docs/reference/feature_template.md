# 機能ドキュメントテンプレート

mobile 観点で機能仕様を記述する際の共通テンプレートです。
機能ごとに `mobile/docs/design-doc/<feature>.md` としてコピーして使います。
このファイルは `mobile/docs/reference/feature_template.md` に配置されています。

## 1. このタスクの目的

- 1〜2 行で機能の目的を記述する

## 2. 今回の担当領域

- `mobile` / `backend` / `ml` のどれか
- 複数領域にまたがる場合は主担当を明記

## 3. 今回編集してよい範囲

- 例: `mobile/` 配下のみ
- 他領域への依存がある場合は docs に記録する（直接編集しない）

## 4. 参照する共通 docs

- `../../AGENTS.md`
- `../../ARCHITECTURE.md`
- `../reference/task_decomposition.md`
- `../../../docs/MVP_SCOPE.md`
- `../../../docs/product-specs/<該当仕様>.md`

## 5. 今回扱う機能範囲

- 画面単位・フロー単位で列挙する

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

- スコープ外を明示する（スコープ逸脱を防ぐ）

## 9. エージェントに渡す指示の骨子

特定 AI に依存しない形で、エージェントに渡す前提・タスク・境界を列挙する。

```text
前提:
- 本機能の仕様は mobile/docs/design-doc/<feature>.md と docs/MVP_SCOPE.md を正とする
- 編集可能なのは mobile/ 配下のみ
- backend / ml は別担当

やってほしいこと:
1. mobile/docs/design-doc/<feature>.md を必要に応じて更新する
2. mobile/lib/ に必要な画面設計または実装骨格を追加する
3. 他領域への依存があれば mobile/docs/ に記録する
4. backend/ と ml/ は編集しない
```
