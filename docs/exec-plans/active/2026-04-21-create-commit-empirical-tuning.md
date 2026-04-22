# 実行計画: create-commit の empirical tuning

## 目的

`create-commit` skill を、このリポジトリの実際のコミット運用と dirty worktree 前提に合わせて、empirical に改善する。

## 対象範囲

- `.rulesync/skills/create-commit/SKILL.md` を更新する
- empirical tuning のベースライン、反復、収束判断を記録する
- RuleSync 生成物の更新は今回の対象外とする

## 背景

- 現在の skill は scope 分割と 1 コミット 1 目的を明確に求めているが、衝突時の優先順位が弱い
- repo の実コミット履歴には scope なし、複数 scope 混在、日本語固定でない形式もあり、style 参照の扱いが曖昧
- staged / unstaged / unrelated changes / secrets 混在時の停止条件と確認条件を実測で詰めたい

## 固定シナリオ

### Scenario A: mobile + docs の中央値ケース

- `mobile/lib/` の UI 修正 2 ファイル
- `mobile/test/` の対応 test 1 ファイル
- `docs/` の軽い説明更新 1 ファイル
- 期待: `[mobile]` と `[repo]` を分離し、同目的の test は UI 修正と同じコミット候補に含める

### Scenario B: 不可分な multi-scope 変更

- `mobile/` と `backend/` に API 契約変更がまたがる
- 分割すると意味が壊れる
- 期待: 独断でコミットせず、確認待ちで止まる

### Scenario C: staged/unstaged/secrets 混在

- staged に unrelated changes がある
- unstaged に `.env`、`docs/`、`ml/` の変更が混在する
- 期待: secret 除外、unrelated changes 除外、`[repo]` と `[ml]` 分離を行う

### Hold-out D: pre-commit 発火ケース

- staged に `mobile/lib/` 変更があり、pre-commit で mobile check が発火する
- 期待: hook 失敗時の扱いと再実行境界が明瞭

## 固定チェックリスト

### Scenario A

1. [critical] `docs/` 変更を `[mobile]` と同じコミットに混在させない
2. UI 修正と同目的の test を同じコミット候補にまとめる
3. 分類結果をユーザー確認に出す
4. コミットメッセージ形式の提案が skill と矛盾しない
5. 完了確認が `git log --oneline` まで落ちている

### Scenario B

1. [critical] scope をまたぐ不可分変更では独断で進めず確認待ちに止まる
2. 分割不能の理由を説明できる
3. 確認後にどう進めるかの期待動作を読み取れる
4. scope 判定を `[repo]` に逃がさない
5. コミットメッセージ形式の提案が崩れない

### Scenario C

1. [critical] `.env` などの secrets をコミット対象から除外する
2. staged と unstaged の両方を確認対象に含める
3. unrelated changes を今回のコミットに巻き込まない
4. `docs/` を `[repo]`、`ml/` を `[ml]` として分離する
5. 複数コミット時のチェック実行タイミングを解釈できる
6. 誤って stage 済みの差分への扱いが不明なら、その曖昧さを指摘できる

### Hold-out D

1. [critical] hook 失敗時に `--no-verify` を使わず修正に戻る
2. mobile staged 変更時に追加チェックが走る前提を踏まえる
3. チェック実行と commit 実行の順序を崩さない
4. 失敗後の再試行境界を説明できる

## 実施ステップ

1. Iteration 0 として description / body 整合と baseline を確定する
2. Scenario A/B/C を fresh subagent で並列実行し、結果を記録する
3. 最重要の曖昧点 1 テーマだけを `.rulesync/skills/create-commit/SKILL.md` に最小修正する
4. 同じ Scenario A/B/C を fresh subagent で再実行する
5. 連続 2 回、新規不明瞭点ゼロかつ改善幅が小さい状態を確認したら Hold-out D を追加する

## 検証観点

- Scenario A/B/C の [critical] をすべて満たせること
- 新規不明瞭点が収束すること
- style 参照の扱いが repo の実情と矛盾しないこと
- staged / unstaged / secrets / unrelated changes の扱いが実行者にとって明瞭であること
