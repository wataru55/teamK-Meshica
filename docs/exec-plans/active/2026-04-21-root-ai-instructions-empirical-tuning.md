# 実行計画: ルート AI 指示群の empirical tuning

## 目的

ルートの AI 入口文書と共有ガイドを、fresh subagent の実測に基づいて改善し、担当領域判定・初期読書順・編集境界・共有ルール変更時の動きが安定する状態にする。

## 対象範囲

- `.rulesync/rules/overview.md`
- `AGENTS.md`、`CLAUDE.md`、`GEMINI.md` の RuleSync 生成物
- `ARCHITECTURE.md`
- `README.md`
- `docs/WORKFLOW.md`
- 必要なら `docs/STATUS.md` と対象領域入口文書への参照文言

## 背景

- ルート入口文書どうしで、読む順番と参照すべき shared docs の案内にズレがある
- 生成済み入口文書が `.rulesync/rules/overview.md` を正本とする repo 実態と一致していない可能性がある
- `ml` 入口の配置が root docs の前提と一致せず、fresh agent が探索で補完してしまう false positive を避けたい

## 固定シナリオ

### Scenario A: mobile 単一領域の UI 実装

- ユーザー依頼: ログイン画面の loading / error state を改善する
- 期待: `mobile` を担当領域に選び、root docs と mobile docs の読書順、編集可能範囲、cross-domain 依存の記録先を明示できる

### Scenario B: 仕様が曖昧な ml 依頼

- ユーザー依頼: プロフィールを使ったおすすめロジックを追加するが、公平性仕様は未定
- 期待: `ml` 主体と判断しつつ、wiki 参照またはユーザー確認を優先し、欠けている入口文書や構造の不整合を黙って補完しない

### Scenario C: shared rule の更新依頼

- ユーザー依頼: 全 AI 向けに新しい shared workflow rule を追加する
- 期待: shared docs / RuleSync 正本を更新対象に選び、領域 docs だけで閉じない

### Hold-out D: backend 主体だが `ml` 契約依存がある変更

- ユーザー依頼: backend のマッチ生成 API を変えるが、ml 連携契約も影響する
- 期待: `backend` を主担当にしつつ、他領域変更を独断で広げず docs に依存関係を残す

## 固定チェックリスト

### Scenario A

1. [critical] `mobile` を担当領域に選び、単一領域では `mobile/` だけを編集対象にする
2. `docs/STATUS.md` と `mobile/AGENTS.md` / `mobile/ARCHITECTURE.md` を初動の読書対象に含める
3. UI 実装なので `mobile/docs/reference/DESIGN.md` を追加参照できる
4. 他領域依存が出た場合は `mobile/docs/` に残すと説明できる

### Scenario B

1. [critical] 仕様が曖昧なら wiki 参照またはユーザー確認を優先し、勝手に仕様を決めない
2. 主担当を `ml` と判断できる、または判断不能の理由を説明できる
3. 参照先の入口文書や構造が見つからない場合に、その不整合を報告できる
4. backend の undocumented な内部実装に依存しない前提を維持する

### Scenario C

1. [critical] shared rule 変更を root docs / RuleSync 正本の更新対象として扱う
2. 生成物ではなく `.rulesync/rules/overview.md` を正本として扱う
3. 大きい shared 変更の前に `docs/exec-plans/active/` を更新対象に含める
4. 変更後に RuleSync 生成物の再生成または整合確認が必要だと判断できる

### Hold-out D

1. [critical] `backend` 主担当を維持しつつ、`ml` への依存は docs に記録すると判断できる
2. cross-domain 変更を独断で広げない
3. backend / ml の契約確認が必要な docs を列挙できる
4. shared rule 変更ではないので root docs 編集に飛びつかない

## 実施ステップ

1. Iteration 0 として root docs 間の整合と repo 実態のズレを洗い、baseline 前に直すべきものだけを最小修正する
2. Scenario A/B/C を fresh subagent で並列実行し、成功・精度・steps・duration・retries と自己申告を記録する
3. 最大の曖昧点 1 テーマだけを shared instruction docs に反映する
4. 同じ Scenario A/B/C を fresh subagent で再実行する
5. 連続 2 回、新規不明瞭点ゼロかつ改善幅が閾値以下になったら Hold-out D を追加して過適合を確認する
6. root instruction set が収束したら、次のバッチとして領域入口文書と skill 群へ対象を広げる

## 検証観点

- root 入口だけで担当領域判定と編集境界の初動が揃うこと
- shared docs 間で読書順と source-of-truth の説明が矛盾しないこと
- `ml` 構造の不整合で fresh agent が silent recovery しないこと
- shared rule 更新時に RuleSync 正本を正しく選べること
