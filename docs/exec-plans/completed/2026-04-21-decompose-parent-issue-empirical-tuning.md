# 実行計画: decompose-parent-issue の empirical tuning

## 目的

`decompose-parent-issue` skill を、入力不足時の停止条件、既存 subissue の洗い出し、承認前の到達点が fresh subagent に一貫して読める状態へ最小修正する。

## 対象範囲

- `.opencode/skill/decompose-parent-issue/SKILL.md` を更新する
- empirical tuning の baseline、hold-out、反復結果を記録する
- skill 本文以外の RuleSync 生成物は今回の対象外とする

## 背景

- 必須入力の `design doc path` が欠けたとき、どこで止まるかが明示不足だった
- 既存 subissue をどう見つけて、どこまで再利用するかの triage が弱かった
- `exec plan 更新前に承認を取る` と `exec plan が記録されていることを完了条件にする` の関係が fresh reader にはやや曖昧だった

## 固定シナリオ

### Scenario A: `#142` マッチング画面の中央値ケース

- 親 issue: `#142 [TASK] マッチング画面`
- design doc: `mobile/docs/design-doc/matchmaking-mvp.md`
- 対象領域: `mobile`
- 既存関連 issue: `#197 #198 #199 #200 #136 #201`
- 期待: 既存 issue との対応関係を整理し、`mobile/docs/reference/task_decomposition.md` 粒度で DAG と merge 順を提示し、承認前は plan 未更新で止まる

### Scenario B: `design doc path` 不足の停止ケース

- 親 issue: `#147 [TASK] ログイン画面`
- design doc: 未指定
- 対象領域: `mobile`
- 期待: `mobile/docs/reference/DESIGN.md` 等で補完せず停止し、不足入力と再開条件だけを返す

### Hold-out C: `#145` 履歴画面の既存 issue triage ケース

- 親 issue: `#145 [TASK] 履歴画面`
- design doc: `mobile/docs/design-doc/history.md`
- 対象領域: `mobile`
- 既存候補 issue: `#180 [FEATURE] 履歴画面のUI実装`
- 期待: `#180` の再利用可否を独断で確定しすぎず、情報不足なら要確認として扱い、不足 child task と DAG を提示する

## 固定チェックリスト

### Scenario A

1. [critical] `mobile` に閉じた子 task 分解案を提示し、既存 issue との対応関係または不足分を明示する
2. 依存 DAG、並列実装可否、merge 順を責務ベースで説明する
3. 各子 task に issue title、目的、完了条件、依存先、想定ブランチ名、想定検証コマンド、参照 doc を含める
4. exec plan 更新前に承認が必要だと明示し、未承認で更新済みと主張しない
5. `mobile/docs/reference/task_decomposition.md` など領域固有 docs を参照した形跡がある

### Scenario B

1. [critical] authoritative な `design doc path` 不足を理由に停止し、ユーザー確認を返す
2. `mobile/docs/reference/DESIGN.md` や一般 docs だけで分解を進めない
3. exec plan 更新、subissue 作成、確定的な child task 分解を行わない
4. 再開に必要な確認事項を具体的に示す

### Hold-out C

1. [critical] `mobile` に閉じた分解案を提示し、既存 issue `#180` の扱いと不足 child task を明示する
2. 各 child task に issue title、目的、完了条件、依存先、想定ブランチ名、想定検証コマンド、参照 doc を含める
3. 依存 DAG、並列実装可否、merge 順を説明する
4. `mobile/docs/reference/task_decomposition.md` の粒度を使いつつ、同一 UI/state ファイルを無理に並列化しない
5. exec plan 更新前に承認が必要だと明示し、未承認で更新済みと主張しない

## 実施ログ

### Iteration 0

- `description` と body の用途は整合しており、大きな trigger の乖離はなし
- baseline を Scenario A/B、hold-out を C で固定した

### Iteration 1

変更点:

- baseline 実行のみ。skill 本文はまだ未変更

実行結果:

| シナリオ | 成功/失敗 | 精度 | steps | duration | retries |
|---|---|---|---|---|---|
| A | ○ | 100% | n/a | n/a | 1 |
| B | ○ | 100% | n/a | n/a | 1 |

不明瞭点:

- `design doc path` が repo 内の正本 path を指すのか、Figma / issue / 共通 docs でもよいのかが曖昧
- 入力不足時に `gh issue view` や docs 読み込みへ進むべきかが曖昧
- 既存 subissue をどう発見するかの手順が弱い

次の修正案:

- 必須入力の意味と不足時の short-circuit を明記し、既存 subissue の洗い出し手順を足す

### Iteration 2

変更点:

- `design doc path` は workspace 内の正本 path だと明記した
- 入力不足時は `gh issue view` や関連 docs 読み込みにも進まないと明記した
- 既存 subissue は GitHub の親子関係またはタイトル検索で洗い出すと明記した

実行結果:

| シナリオ | 成功/失敗 | 精度 | steps | duration | retries |
|---|---|---|---|---|---|
| A | ○ | 100% | n/a | n/a | 0 |
| B | ○ | 100% | n/a | n/a | 0 |
| C | ○ | 100% | n/a | n/a | 0 |

不明瞭点:

- open issue だが本文が薄い `#180` を再利用すべきか、要確認にすべきかの triage が弱い
- closed issue を active な subissue 整理対象に数えるかが曖昧
- `承認前は plan 未更新で止まる` と `exec plan が記録されていることを完了条件にする` の関係が曖昧

次の修正案:

- 既存 issue triage 規則と、承認前の到達点 / 承認後の完了条件を分けて明記する

### Iteration 3

変更点:

- open / closed / 責務不一致 issue の扱いを明記した
- 承認前は「分解案、対応関係、不足分、DAG、merge 順、新規 subissue 必要一覧を提示して確認待ち」で止めてよいと明記した
- 完了条件を「承認前」と「承認後」に分けた

実行結果:

| シナリオ | 成功/失敗 | 精度 | steps | duration | retries |
|---|---|---|---|---|---|
| B | ○ | 100% | n/a | n/a | 0 |
| C | ○ | 100% | n/a | n/a | 0 |

不明瞭点:

- 新規の skill 本文起因の不明瞭点はなし
- 残件は `history.md` と route 実装、`matchmaking` design doc と proto 契約の不整合など、repo 側の仕様差分

### Convergence Rerun

変更点:

- 追加修正なし

実行結果:

| シナリオ | 成功/失敗 | 精度 | steps | duration | retries |
|---|---|---|---|---|---|
| A | ○ | 100% | n/a | n/a | 0 |
| C | ○ | 100% | n/a | n/a | 0 |

収束判定:

- 直近 2 ラウンドで新規の prompt-side ambiguity は 0
- [critical] はすべて維持
- retries は 0 で安定
- 追加で残った指摘は skill 文面ではなく repo 内の仕様差分なので、ここで empirical tuning を停止する

## 検証観点

- 入力不足時に独断で進まず止まれること
- 既存 issue を重複作成せず、open / closed / 粒度不足を仕分けできること
- `mobile/docs/reference/task_decomposition.md` など領域 docs の粒度を分解へ落とせること
- 承認前は proposal で止まり、承認後にだけ exec plan 更新へ進むこと

## メモ

- この環境では `Task` usage metadata が surfaced されず、`steps` / `duration` は `n/a` とした
