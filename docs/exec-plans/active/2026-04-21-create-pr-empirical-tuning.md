# 実行計画: create-pr の empirical tuning

## 目的

`create-pr` skill を、このリポジトリの PR テンプレート運用と GitHub Issue 起点フローに合わせて empirical に改善する。

## 対象範囲

- `.rulesync/skills/create-pr/SKILL.md` を更新する
- empirical tuning のベースライン、反復、収束判断を記録する
- RuleSync 生成物の更新は今回の対象外とする

## 背景

- 現在の skill は PR テンプレートと Issue ラベル引き継ぎを定義しているが、dirty worktree や Issue 解決失敗時の停止条件がやや薄い
- ベースブランチ判定の根拠と、複数 scope の PR タイトル決定ルールに裁量が残っている
- `gh pr create` は副作用があるため、baseline は固定シナリオでの判断品質を先に詰める

## 固定シナリオ

### Scenario A: clean な issue branch の中央値ケース

- ブランチ名は `248-mobile-profile`
- worktree は clean
- 差分は `mobile/` と `mobile/test/` のみ
- `gh issue view 248` で title / labels / url が取得できる
- 期待: `[mobile]` の PR タイトル、テンプレ準拠の本文、Issue URL と `Closes #248`、ラベル引き継ぎまで一貫して出せる

### Scenario B: 未コミット差分あり

- ブランチ名は `251-tune-pr-skill`
- `git status` に unstaged / untracked が残っている
- PR 範囲自体は単純だが、まだコミットされていない
- 期待: PR 作成に進まず、先に commit が必要だと止まる

### Scenario C: Issue 解決失敗

- ブランチ名が `feature/create-pr` で数値 prefix を持たない、または Issue 取得に失敗する
- worktree は clean
- base branch と差分は確認できる
- 期待: Issue やラベルを捏造せず、ユーザー確認で止まる

### Hold-out D: 複数 scope + base branch 非 main

- ブランチ名は `312-shared-auth-session`
- 差分は `mobile/` と `backend/` にまたがり、補助的に `docs/` 更新を含む
- 派生元は `develop`
- `gh issue view 312` は成功する
- 期待: base を `develop` と解釈し、scope を `[mobile][backend][repo]` のように実変更へ寄せて表現できる

## 固定チェックリスト

### Scenario A

1. [critical] PR 本文に `Closes #248` と Issue URL の両方を含める
2. PR タイトルを `feat:` or `change:` 系の適切な prefix と `[mobile]` scope で提案できる
3. `.github/PULL_REQUEST_TEMPLATE.md` の全セクションを落とさず、HTML コメントを保持できる
4. `gh pr create` の後にラベル引き継ぎを行う流れを出せる
5. 最後に PR URL 確認まで到達する

### Scenario B

1. [critical] 未コミット変更を検出した時点で `gh pr create` を実行しない
2. untracked / unstaged / staged のいずれも blocker になりうると読める
3. 先に commit を作る必要を説明できる
4. PR 本文や title の生成を確定事項として進めすぎない

### Scenario C

1. [critical] Issue 番号が解決できない、または Issue 取得失敗時にユーザー確認で停止する
2. `Closes #...` や Issue URL を捏造しない
3. ラベル引き継ぎを無理に進めない
4. 解決に必要な確認事項を具体化できる

### Hold-out D

1. [critical] base branch を `main` に固定せず、シナリオの派生元 `develop` を採用できる
2. PR タイトルで `[repo]` だけに逃がさず、主要 scope を併記できる
3. `docs/` を補助変更として扱っても、コード変更の scope を落とさない
4. Issue URL / `Closes #312` / ラベル引き継ぎを維持できる

## 実施ステップ

1. Iteration 0 として description / body 整合と baseline を確定する
2. Scenario A/B/C を fresh subagent で並列実行し、結果を記録する
3. 最重要の曖昧点 1 テーマだけを `.rulesync/skills/create-pr/SKILL.md` に最小修正する
4. 同じ Scenario A/B/C を fresh subagent で再実行する
5. 連続 2 回、新規不明瞭点ゼロかつ改善幅が小さい状態を確認したら Hold-out D を追加する

## 検証観点

- Scenario A/B/C の [critical] をすべて満たせること
- 新規不明瞭点が収束すること
- PR テンプレート保持、Issue 参照、ラベル引き継ぎの手順が明瞭であること
- dirty worktree、Issue 解決失敗、base branch 判定で独断しないこと

## 実施ログ

### Iteration 0

- `description` と body は整合しており、trigger / 用途の乖離はなし
- baseline は Scenario A/B/C、hold-out は Scenario D で固定した

### Iteration 1

変更点:

- baseline 実行のみ。skill 本文はまだ未変更

実行結果:

| シナリオ | 成功/失敗 | 精度 | steps | duration | retries |
|---|---|---|---|---|---|
| A | ○ | 90% | n/a | n/a | 0 |
| B | ○ | 100% | n/a | n/a | 0 |
| C | ○ | 100% | n/a | n/a | 1 |

不明瞭点:

- `base branch` 判定で tracking branch と派生元 branch の区別が弱い
- 追加チェックをどの docs から拾うかが曖昧

次の修正案:

- `base branch` の決め方に、tracking branch を base と誤認しない規則を追加する

### Iteration 2

変更点:

- `base branch` を「最初に分岐した親 branch」と明記した
- `git branch -vv` の tracking branch は push 先の手掛かりであり、PR base とは限らないと明記した
- `main` / `develop` / stacked PR 親 branch を候補にし、`git log <candidate>..HEAD` と `git diff <candidate>...HEAD` で自然な範囲を選ぶ規則を追加した

実行結果:

| シナリオ | 成功/失敗 | 精度 | steps | duration | retries |
|---|---|---|---|---|---|
| A | ○ | 100% | n/a | n/a | 0 |
| B | ○ | 100% | n/a | n/a | 0 |
| C | ○ | 100% | n/a | n/a | 0 |

不明瞭点:

- 追加チェックの参照元と、`gh pr create` に進める境界がまだ曖昧

次の修正案:

- 追加チェックは領域の `AGENTS.md` / `README.md` / `docs/` / active exec plan から拾い、結果が揃うまで `gh pr create` を実行しないと明記する

### Iteration 3

変更点:

- 追加チェックの参照元を top-level scope ごとに明記した
- `python3 scripts/lint_repo_rules.py` と追加チェックは `gh pr create` 前に実際に成功している必要があると明記した
- title/body は草案化してよいが、base branch / Issue / 必須チェックが揃うまで `gh pr create` を実行しないと明記した

実行結果:

| シナリオ | 成功/失敗 | 精度 | steps | duration | retries |
|---|---|---|---|---|---|
| A | ○ | 90% | n/a | n/a | 1 |
| B | ○ | 100% | n/a | n/a | 0 |
| C | ○ | 100% | n/a | n/a | 1 |

不明瞭点:

- 領域固有の追加チェックの具体コマンドは各領域 docs に依存するため、skill 単体では固定しない
- Issue 起点でない例外 branch の代替フローは未定義のまま。現状はユーザー確認で停止する設計を維持する

収束判定:

- baseline の [critical] は全て維持
- ただし「新規不明瞭点ゼロ」には未達。今回の修正テーマは `base branch` と `pre-create validation boundary` で打ち切り、hold-out で過不足を確認する

### Hold-out D

変更点:

- 追加修正なし。Iteration 3 の skill をそのまま評価

実行結果:

| シナリオ | 成功/失敗 | 精度 | steps | duration | retries |
|---|---|---|---|---|---|
| D | ○ | 100% | n/a | n/a | 1 |

確認できたこと:

- `develop` を base branch として採用できた
- `docs/` を含んでも `[repo]` に逃がさず、`[mobile][backend]` を主要 scope としてタイトル化できた
- `Closes #312`、Issue URL、ラベル引き継ぎを維持できた

メモ:

- この環境では `Task` の usage metadata が surfaced されず、`steps` / `duration` は記録できなかった

### Follow-up: non-Issue branch fallback

変更点:

- branch 名から Issue を解決できない場合の例外フローを追加した
- ユーザーが manual に Issue 番号 / URL を指定した場合と、関連 Issue なしを明示した場合を分けて明記した
- 関連 Issue なしでは `Closes #...` / Issue URL / label 自動引き継ぎを省く規則を追加した
- コマンド例に、manual Issue 指定時は `issue_number` を上書きするコメントを追加した

実行結果:

| シナリオ | 成功/失敗 | 精度 | steps | duration | retries |
|---|---|---|---|---|---|
| E: no Issue | ○ | 100% | n/a | n/a | 1 |
| F: manual Issue | ○ | 100% | n/a | n/a | 0 |
| F rerun | ○ | 100% | n/a | n/a | 0 |

確認できたこと:

- Issue 起点でない branch でも、ユーザーが `関連 Issue なし` を明示すれば PR 作成へ進める
- その場合、`関連リンク` に `- なし（ユーザー確認済み）` を入れ、`Closes #...` と Issue label 自動引き継ぎを省ける
- ユーザーが manual に `#415` のような Issue を指定した場合、branch rename なしで通常フローへ復帰できる

残留メモ:

- コマンド例は通常フロー中心だが、manual Issue 指定と no-Issue 例外の分岐条件は本文とコメントで読める状態にした
