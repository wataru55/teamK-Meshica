# 実行計画: 親 issue 分解と subissue / PR skill の追加

## 目的

親 issue と design doc を起点に、子 task への分解、subissue 作成、子 task の選択実装、PR 作成後の review 対応までを repo ルールに沿って進められる skill 群を追加する。

## 対象範囲

- `.rulesync/skills/decompose-parent-issue/SKILL.md` を追加する
- `.rulesync/skills/create-subissues/SKILL.md` を追加する
- `.rulesync/skills/implement-child-prs/SKILL.md` を追加する
- `.rulesync/skills/fix-pr-review/SKILL.md` を追加する
- RuleSync 生成物を更新する

## 背景

- 現在の repo には `create-commit`、`create-pr`、`fix-ai-review` はあるが、親 issue を design doc から子 task へ分解する skill がない
- 分解と subissue 作成を 1 skill に混ぜると、既存 subissue があるケースを扱いづらい
- 子 task をどこまで実装するかをユーザーに確認しつつ、並列実装から PR 作成まで進める orchestration skill がない
- PR review 対応については AI review 向け skill はあるが、人間 review を含めて修正、返信、thread resolve まで進める skill がない

## 実施ステップ

1. 既存 skill と repo docs を確認し、新 skill の責務境界を固める
2. `decompose-parent-issue` を追加し、親 issue と design doc から子 task / 既存 subissue 対応 / DAG / exec plan を整理できるようにする
3. `create-subissues` を追加し、分解結果をもとに不足している subissue だけを作れるようにする
4. `implement-child-prs` を追加し、`decompose-parent-issue` 実行有無と子 task の実行範囲をユーザーに確認した上で並列実装から PR 作成まで進められるようにする
5. `fix-pr-review` を追加し、人間 review を必須対応、AI review を triage 対象として扱えるようにする
6. RuleSync 生成物を再生成する
7. `rulesync generate --check --config rulesync.jsonc` と `python3 scripts/lint_repo_rules.py` で確認する

## 検証観点

- 新しい skill が `.rulesync/skills/` と生成先の両方に存在すること
- `decompose-parent-issue` が subissue 作成を含まず、既存 subissue と不足分を整理すること
- `create-subissues` が不足している subissue だけを作ること
- `implement-child-prs` が `decompose-parent-issue` の実行有無をユーザーへ確認すること
- `implement-child-prs` に「どの子 task までやるか」をユーザーへ確認する手順があること
- `implement-child-prs` の終了条件が PR 作成までに固定されていること
- `implement-child-prs` が PR 作成後に `fix-pr-review` を実行するかユーザーへ確認すること
- `fix-pr-review` が人間 review を全件対応対象として扱うこと
- `fix-pr-review` が修正後にユーザー確認を挟み、承認後にのみ commit / push / PR 返信 / thread resolve を行うこと
