# 実行計画: fix-ai-review の repo 向け調整

## 目的

`fix-ai-review` を、このリポジトリで実際に動いている Codex と Claude の PR review 運用に合わせて調整する。

## 対象範囲

- `.rulesync/skills/fix-ai-review/SKILL.md` を更新する
- 必要なら RuleSync 生成物を更新する
- repo ルールに沿って判断基準を repo 固有のものへ置き換える

## 背景

- 現在の `fix-ai-review` は GitHub Copilot 前提になっている
- この repo では Codex は `chatgpt-codex-connector[bot]`、Claude は `github-actions[bot]` 経由でレビューが付く
- Claude の総評は review comment だけでなく issue comment にも投稿される

## 実施ステップ

1. 現在の skill と repo の review 運用を確認する
2. reviewer 判定と取得 API を Codex / Claude 向けに更新する
3. 判断基準を `AGENTS.md` と各領域 docs に合わせて更新する
4. RuleSync 生成物を再生成する
5. `rulesync generate --check --config rulesync.jsonc` と `python3 scripts/lint_repo_rules.py` で確認する

## 検証観点

- Codex review comment を拾えること
- Claude review comment と issue comment の両方を拾えること
- reviewer ごとの出力が見分けられること
- repo 固有ルールに照らして対応要否を判断できること
