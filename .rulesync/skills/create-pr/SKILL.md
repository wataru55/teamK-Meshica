---
name: create-pr
description: PRテンプレートに沿ったPull Requestの作成を支援
targets: ["*"]
---

## 概要

このプロジェクトの `.github/PULL_REQUEST_TEMPLATE.md` に準拠した PR を作成する。

基本フローでは、現在のブランチが GitHub Issue から作成されていることを前提に、ブランチ名先頭の issue 番号から関連 Issue を特定し、PR 本文と PR ラベルへ反映する。
Issue 起点でない例外 branch では、関連 Issue の有無をユーザー確認してから進める。

## 事前確認

以下のコマンドを並列で実行し、現在の状態を把握する。

1. `git status` - 未コミットの変更やリモートとの同期状態を確認
2. `git branch --show-current` - 現在のブランチ名を確認
3. `git branch -vv` - tracking branch と派生元の手掛かりを確認
4. `git log --oneline --decorate -20` - 直近コミットを確認

## 未コミットの変更がある場合

事前確認で未コミットの変更（untracked files、unstaged changes、staged changes）が検出された場合は、先にコミットしてから PR を作成する。

## ベースブランチ

ベースブランチは、現在のブランチが最初に分岐した親ブランチを基本とする。
`git branch -vv` の tracking branch は push 先の手掛かりであり、PR の base branch と同一とは限らない。

次の順で判断する。

1. `main`、`develop`、stacked PR の親ブランチなど、現在のブランチが差分を積んでいる候補を洗い出す
2. `git log <candidate>..HEAD --oneline` と `git diff <candidate>...HEAD` が自然な PR 範囲になる候補を採用する
3. 候補が複数残る場合、または stacked branch かどうか判断できない場合は、PR 作成前にユーザーへ確認する
4. `origin/<current-branch>` は tracking branch であり、base branch と誤認しない

ベースブランチを確定したら、以下で PR 範囲を確認する。

1. `git log <base-branch>..HEAD --oneline`
2. `git diff <base-branch>...HEAD`

## Issue 特定とラベル引き継ぎ

このリポジトリでは、通常は Issue から作成されたブランチ名を `123-short-description` 形式で扱う。

通常フロー:

1. `git branch --show-current` の結果から、先頭の数字を Issue 番号として取り出す
2. `gh issue view <issue-number> --json title,labels,url` で Issue 情報を取得する
3. Issue URL を PR 本文の `関連リンク` に記載する
4. `Closes #<issue-number>` を PR 本文に含める
5. Issue の `labels[].name` を PR にそのまま引き継ぐ

例外フロー:

6. ブランチ名から Issue 番号を解決できない場合は、関連 Issue があるかをユーザーに確認する
7. ユーザーが Issue 番号または Issue URL を指定した場合は、その Issue を `gh issue view` で取得し、通常フローの 3-5 に戻る
8. ユーザーが「関連 Issue なし」を明示した場合は、`Closes #...` と Issue URL は入れず、Issue ラベルの自動引き継ぎもしない
9. 関連 Issue なしで進める場合は、`関連リンク` に `- なし（ユーザー確認済み）` またはユーザーが指定した参考リンクだけを記載する
10. 関連 Issue の有無や例外運用の可否が確定できない場合は、PR 作成前に停止してユーザー確認を待つ

## チェック実行

PR を作成する前に、最低限以下を実行する。

```bash
python3 scripts/lint_repo_rules.py
```

対象領域に追加の検証コマンドが docs に明記されている場合は、それも合わせて実行する。
追加チェックは、差分に含まれる top-level scope ごとに、その領域の `AGENTS.md`、`README.md`、`docs/`、関連する active exec plan を優先して確認する。

`python3 scripts/lint_repo_rules.py` と追加チェックは、`gh pr create` の前に実際に成功している必要がある。
必要なチェックコマンドや結果が判断できない場合は、成功を仮定して進めず、PR 作成前にユーザーへ確認する。

PR title や PR body の草案は先に組み立ててよいが、base branch、Issue 情報、必須チェックが揃うまでは `gh pr create` を実行しない。

問題がある場合は修正してから PR を作成する。

## PRテンプレート形式

PR ボディは `.github/PULL_REQUEST_TEMPLATE.md` に合わせて、以下のセクションで構成する。

| セクション | 内容 |
|------------|------|
| 概要 | PR の背景・目的・概要 |
| 関連リンク | 関連 Issue や参考リンク |
| 詳細、懸念点など | 概要に書ききれない詳細 |
| やり残し | この PR で扱わない残件 |
| 影響範囲 | 影響を受ける機能や領域 |
| 動作エビデンス | スクショや動画 |
| レビューポイント | レビュワーに見てほしい点 |
| 備考 | 補足情報 |

テンプレート内の HTML コメントは削除せず、そのまま残す。

## PRタイトルのprefixとscopeルール

PR タイトルは、以下の形式にする。

```text
prefix: [scope] 日本語タイトル
prefix: [scope][scope] 日本語タイトル
```

scope は変更対象に合わせて `[mobile]`、`[backend]`、`[ml]`、`[repo]` を使う。
複数領域にまたがる PR では、`[mobile][backend]` のように複数 scope を並べてよい。
repo 全体に効く変更は `[repo]` を使う。

prefix には以下を使用する。

| prefix | 用途 |
|--------|------|
| `feat:` | 機能追加、新規開発 |
| `fix:` | バグ修正 |
| `change:` | 仕様変更 |
| `refactor:` | 振る舞いを変えないリファクタリング |
| `docs:` | ドキュメント更新 |
| `add:` | 新規ファイルや設定の追加 |
| `chore:` | その他の雑多な変更 |

例: `feat: [mobile] ユーザー登録導線を追加`、`feat: [mobile][backend] ログイン導線と認証APIを接続`、`docs: [repo] PR 作成スキルを更新`

## PR作成コマンド

通常フローでは `gh pr create` で PR を作成し、その後 `gh pr edit` で Issue ラベルを引き継ぐ。

```bash
branch="$(git branch --show-current)"
issue_number="${branch%%-*}"

# 例外: branch 名から解決できない場合
# - ユーザーが関連 Issue を指定したら、その番号で issue_number を上書きして続行する
# - ユーザーが「関連 Issue なし」を明示したら、issue_number を使う処理と label 引き継ぎを省く
# issue_number="415"

case "$issue_number" in
  ''|*[!0-9]*)
    echo "Issue number could not be resolved from branch: $branch" >&2
    exit 1
    ;;
esac

issue_url="$(gh issue view "$issue_number" --json url -q '.url')"

pr_url="$(gh pr create --base "<base-branch>" --title "docs: [repo] PRタイトル" --body "$(cat <<EOF
## 概要
<!-- PRの背景・目的・概要 -->


## 関連リンク
<!-- Issueのリンクを貼る-->

- Closes #$issue_number
- $issue_url


## 詳細、懸念点など
<!-- 概要に記述しなかった部分を記述 -->


## やり残し
<!-- このPRで触れなかった部分や別PRで対応する部分などを記述 -->


## 影響範囲
<!-- 影響を及ぼす範囲や他の機能への影響 -->


## 動作エビデンス
<!-- スクショや動画を添付 -->


## レビューポイント
<!-- レビュワーへレビューしてほしい箇所を明記 -->


## 備考
<!-- その他残しておきたい情報 -->
EOF
)")"

gh issue view "$issue_number" --json labels -q '.labels[].name' | while IFS= read -r label; do
  [ -n "$label" ] || continue
  gh pr edit "$pr_url" --add-label "$label"
done
```

Issue 起点でない例外フローでは、ユーザーが関連 Issue を指定した場合だけ `issue_number` / `gh issue view` / `gh pr edit --add-label` を使う。
ユーザーが「関連 Issue なし」を明示した場合は、`関連リンク` を `- なし（ユーザー確認済み）` または参考リンクだけに置き換え、`Closes #...` とラベル自動引き継ぎは行わない。

## 手順まとめ

1. `git status`、`git branch --show-current`、`git branch -vv`、`git log --oneline --decorate -20` で状態確認
2. 未コミットの変更がある場合は、先にコミットを作成する
3. ベースブランチを確定し、`git log <base-branch>..HEAD --oneline` と `git diff <base-branch>...HEAD` で PR 範囲を確認する
4. `python3 scripts/lint_repo_rules.py` と、必要なら対象領域の追加チェックを実行する
5. 現在のブランチ名から Issue 番号を特定する。解決できない場合は、関連 Issue の有無をユーザーに確認する
6. 関連 Issue がある場合は `gh issue view` で Issue URL とラベルを取得する。関連 Issue なしで進める場合は、その確認結果を `関連リンク` に反映する
7. `gh pr create` で PR を作成する
8. 関連 Issue がある場合のみ `gh pr edit --add-label` で Issue ラベルを PR に引き継ぐ
9. PR の URL を確認する
