---
name: fix-ai-review
description: 現在のブランチのPRに付いたCodex / Claudeレビューを取得し、このrepoの規約に照らして対応要否を判断する
targets: ["*"]
---

## 概要

このスキルは、この repo で実際に動いている 2 系統の PR review を対象にする。

- Codex: `chatgpt-codex-connector[bot]`
- Claude: `github-actions[bot]` が `Run PR Review (Claude)` ラベル付き PR に投稿する review comment / issue comment

GitHub 上の review を集め、ルート docs と対象領域 docs を基準に各指摘の対応要否を判断する。

## 事前確認

以下のコマンドを並列で実行する。

1. `git branch --show-current` - 現在のブランチ名を取得
2. `gh repo view --json nameWithOwner,url` - 対象 repo を取得
3. `gh pr view --json number,title,url,body,additions,deletions,changedFiles,labels` - 現在のブランチに紐づく PR 情報を取得

### PR が存在しない場合

PR が見つからない場合は「現在のブランチに PR が存在しません。先に PR を作成してください。」と伝えて終了する。

### Claude review の有効条件

`github-actions[bot]` のコメントは、PR に `Run PR Review (Claude)` ラベルが付いているときだけ Claude review として扱う。
ラベルがない場合は、通常の CI コメントの可能性があるため対象外にする。

## レビューコメントの取得

PR が見つかったら、`gh repo view` で得た `<owner>/<repo>` と PR 番号を使って以下を取得する。

### 1. Inline review comments

```bash
gh api --paginate repos/<owner>/<repo>/pulls/<pr_number>/comments --jq '.[] | select(.user.login == "chatgpt-codex-connector[bot]" or .user.login == "github-actions[bot]") | {reviewer: .user.login, id: .id, path: .path, line: .line, body: .body, diff_hunk: .diff_hunk, html_url: .html_url}'
```

### 2. Review summary

```bash
gh api --paginate repos/<owner>/<repo>/pulls/<pr_number>/reviews --jq '.[] | select((.user.login == "chatgpt-codex-connector[bot]") or (.user.login == "github-actions[bot]" and (.body // "") != "")) | {reviewer: .user.login, id: .id, state: .state, body: .body, html_url: .html_url}'
```

### 3. Claude の issue comment 総評

Claude は `pulls/<pr_number>/reviews` では body が空で、`issues/<pr_number>/comments` に総評を投稿することがある。

```bash
gh api --paginate repos/<owner>/<repo>/issues/<pr_number>/comments --jq '.[] | select(.user.login == "github-actions[bot]") | {reviewer: .user.login, id: .id, body: .body, html_url: .html_url}'
```

issue comment は、`Run PR Review (Claude)` ラベル付き PR に対するものだけを候補とする。
加えて、本文が Claude review 総評だと判断できるものだけを採用する。
例: `Reviewed Changes`、`Request changes`、`Looks good to me`、`VCAL` などが含まれる。

### レビューが存在しない場合

Codex / Claude の review comment と総評がどちらも見つからない場合は「Codex / Claude によるレビューコメントが見つかりません。」と伝えて終了する。

## 対象ファイルの確認

各 inline comment について、指摘ファイルの該当箇所を読み、前後の文脈を確認する。

判断時は最低限以下を参照する。

- ルート: `AGENTS.md`、`ARCHITECTURE.md`、`README.md`、`docs/WORKFLOW.md`
- `backend/` の指摘: `backend/AGENTS.md`、`backend/ARCHITECTURE.md`
- `mobile/` の指摘: `mobile/AGENTS.md`、`mobile/ARCHITECTURE.md`
- `ml/` の指摘: 対象配下の `AGENTS.md`、`ARCHITECTURE.md`

### RuleSync 生成物への指摘

この repo では `.rulesync/` が正本で、`.claude/` や `.codex/` は生成先になりうる。

- `.claude/skills/<name>/SKILL.md` や `.codex/skills/<name>/SKILL.md` への指摘は、対応する `.rulesync/skills/<name>/SKILL.md` を正本として判断する
- `CLAUDE.md` / `GEMINI.md` への指摘は、必要なら `.rulesync/rules/overview.md` を確認する
- 生成先を直接直すべきではない。修正が必要なら正本を修正し、`rulesync generate --config rulesync.jsonc` で再生成する

## 各指摘の検討

各レビューコメントについて、以下の観点から **修正すべきか** を判断する。

### 修正すべき（対応推奨）

- **repo ルール違反**
  - 単一領域タスクなのに他領域を直接編集している
  - 大きい repo 変更なのに `docs/exec-plans/active/` が更新されていない
  - 会話で決めた内容だけが残り、repo 内 markdown と整合しない
- **RuleSync / AI 入口文書の破綻**
  - `.rulesync/` の正本と `.claude/` / `.codex/` の生成物が矛盾する
  - 生成先を直接編集していて、正本に反映されない
  - AI 入口文書の参照導線が壊れている
- **バックエンド設計ルール違反**
  - `backend` の layer order に反する依存
  - provider 境界を跨いで vendor SDK を直接使っている
  - `mobile` / `ml` 向け API 契約が曖昧になる変更
- **mobile 設計ルール違反**
  - backend の undocumented な挙動に UI が依存している
  - loading / empty / error / failure の扱いが抜ける
  - 他領域依存を docs ではなくコードや prompt だけで決めている
- **ml 設計ルール違反**
  - backend の undocumented field に依存している
  - fallback や契約を docs に残していない
  - MVP の範囲を超えて不必要に複雑化している
- **バグ / 回帰 / 運用破綻の可能性**
  - `gh` コマンドや CI / review workflow が実際には動かない
  - review bot 判定が誤っていて、コメントを拾えない / 別コメントを誤検知する
  - onboarding や repo 運用が壊れる
- **保守性への重大な影響**
  - 同じ知識が複数箇所に分散し、どれが正本か分からなくなる
  - repo の運用ルールと矛盾し、今後の AI 作業で誤解を招く

### 修正不要（スキップ推奨）

- **PR の規模・スコープ外**
  - 本 PR の変更意図から逸脱する大規模リファクタリング提案
- **好みの問題**
  - repo 規約に書かれておらず、動作にも運用にも影響しないスタイル差分
- **既存コード・既存 docs への一般論**
  - 本 PR で触っていない既存箇所への改善提案
- **生成物への直接修正提案**
  - `.claude/` や `.codex/` の生成先だけを直す提案
  - ただし、正本 `.rulesync/` 側の修正が必要なら「対応推奨」に再分類する
- **自動生成ファイルへの指摘**
  - `.g.dart`、`.freezed.dart` など手編集しない生成物への指摘
- **過度な抽象化の提案**
  - 現時点で 1 箇所しか使われていないものへの過剰な汎化提案
- **重複指摘**
  - Codex と Claude が同じ論点を指摘しているだけで、新しい論点が増えていない

## 結果の提示

以下のフォーマットで検討結果をまとめてユーザーに提示する。

---

### PR 情報
- **PR**: #番号 タイトル (URL)
- **規模**: +追加行 / -削除行 / 変更ファイル数
- **Claude review label**: あり / なし

### レビュー総評

| Reviewer | 種別 | 要約 |
|---|---|---|
| Codex / Claude | review summary / issue comment | 総評の要約 |

### 対応推奨

| # | Reviewer | ファイル | 指摘内容（要約） | 理由 |
|---|---|---|---|---|
| 1 | `Codex` | `path/to/file` | 指摘の要約 | repo ルール違反 / バグの可能性 / 保守性 など |

### スキップ推奨

| # | Reviewer | ファイル | 指摘内容（要約） | スキップ理由 |
|---|---|---|---|---|
| 1 | `Claude` | `path/to/file` | 指摘の要約 | PR 範囲外 / 好みの問題 / 生成先への直接修正 など |

必要なら、ファイル列は `generated -> source` の形で示してよい。
例: ``.claude/skills/fix-ai-review/SKILL.md -> .rulesync/skills/fix-ai-review/SKILL.md``

---

## ユーザーへの確認

結果を提示した後、以下を確認する。

1. 「対応推奨」の項目を修正するかどうか
2. 「スキップ推奨」の中で対応したいものがあるか

ユーザーが修正を希望した場合は、該当ファイルを修正する。

## 注意事項

- ルート `AGENTS.md` と対象領域 docs を最優先の判断基準とする
- `github-actions[bot]` はラベル条件付きで Claude review として扱う
- review summary が空でも inline comment や issue comment があればレビューありとみなす
- 同じ論点を Codex と Claude が別々に指摘している場合は、まとめて 1 件として整理してよい
- `.claude/` や `.codex/` を直したくなっても、まず `.rulesync/` の正本を確認する
- RuleSync 系の修正後は `rulesync generate --config rulesync.jsonc` を実行する
- 修正後にコミットが必要な場合は `/create-commit` スキルを使用する
