---
name: clean-worktrees
description: アクティブでない git worktree を安全に整理する
targets: ["*"]
---

## 概要

この skill は、現在の repo に紐づく `git worktree` を確認し、open PR に対応していない worktree と壊れた `prunable` 参照を安全に整理する。

既定では **worktree だけ** を削除し、local branch は削除しない。
branch 整理は別タスクとして、ユーザーの明示依頼がある場合だけ行う。

この skill でいう「アクティブな worktree」は次のいずれかを満たすものとする。

- 現在の worktree
- branch 名が open PR の `headRefName` に一致する worktree
- ユーザーが明示的に keep を指示した worktree / branch

上記に当てはまらない worktree は削除候補として扱う。
closed / merged PR はアクティブに含めない。

## 事前確認

以下を並列で実行し、現在の状態を把握する。

1. `git worktree list --porcelain` - worktree path、branch、`prunable` 状態を確認
2. `git branch --show-current` - 現在の worktree の branch を確認
3. `gh pr list --state open --json number,title,headRefName,url` - open PR の head branch 一覧を取得

必要に応じて、現在の worktree path も確認する。

## `gh` が使えない場合

`gh pr list` が認証やネットワークの問題で失敗した場合、PR ベースの「アクティブ」判定はできない。
この場合は推測で削除を進めない。

次のどちらかをユーザーに確認する。

1. `gh` を使える状態にして再実行する
2. keep したい branch / worktree をユーザーに明示してもらう

## 候補の整理

`git worktree list --porcelain` の結果から、少なくとも以下を整理する。

- keep する worktree
- 削除候補の worktree
- `prunable` な壊れた参照

判定ルール:

1. 現在の worktree path は、PR がなくても常に keep する
2. `branch refs/heads/<name>` の `<name>` が open PR の `headRefName` に一致する worktree は keep する
3. branch が取得できない worktree や detached HEAD は、削除前にユーザー確認を入れる
4. path が実在しない `prunable` worktree は、削除対象ではなく `git worktree prune` の対象として扱う
5. open PR に対応せず、現在の worktree でもないものを削除候補にする

削除候補を出したら、削除前に keep / remove / prune の一覧を短くまとめてユーザーへ共有する。

## 汚れ確認

削除候補の各 worktree について、`git -C "<path>" status --short --branch` で状態を確認する。

- clean: そのまま削除候補
- dirty: 未コミット変更あり。強制削除はユーザー確認が必要
- path missing: `prunable` として扱い、`git worktree prune` 側で整理する

## 削除前の確認ルール

以下を満たす場合は、候補共有のあとに削除を進めてよい。

- ユーザーが worktree cleanup を明示的に依頼している
- 削除候補が clean のみ
- 現在の worktree は候補に含まれていない
- detached HEAD などの曖昧な worktree がない

以下のいずれかがある場合は、`question` tool で確認してから進める。

- dirty な worktree がある
- detached HEAD や branch 不明の worktree がある
- keep / remove 判定が曖昧なものがある
- ユーザーが一部だけ削除したい可能性がある

推奨する選択肢:

- `clean だけ削除`
- `dirty も含めて削除`
- `今回は削除しない`

## 実行手順

### 1. clean worktree の削除

clean な削除候補に対して、`git worktree remove "<path>"` を実行する。

### 2. dirty worktree の削除

dirty な worktree は、ユーザーが明示的に承認した場合だけ `git worktree remove --force "<path>"` を使う。

承認がない限り、dirty worktree は残す。

### 3. 壊れた参照の掃除

`prunable` な参照がある場合は、削除コマンドのあとで `git worktree prune` を実行する。

### 4. 完了確認

最後に `git worktree list --porcelain` を実行し、残っている worktree を確認する。

## 実行時の原則

- `rm -rf` で worktree directory を直接消さない。必ず `git worktree remove` を使う
- 現在の worktree は削除しない。必要ならユーザーに明示確認する
- local branch は削除しない
- 削除対象が clean でも、どれを消すかは実行前に短く共有する
- `prunable` は worktree 実体ではなく metadata の掃除として扱う
- open PR 判定には `headRefName` を使う

## 結果の返し方

完了後は、少なくとも以下をユーザーへ返す。

- keep した worktree
- 削除した worktree
- `prune` で掃除した壊れた参照の有無
- 最終的に残っている worktree 一覧

## 注意事項

- root repo の作業ディレクトリは、open PR がなくても現在の worktree なら通常は残す
- merged 済み PR の branch を使う worktree は inactive として削除候補にしてよい
- branch 名と PR の対応が取れない場合は推測で削除しない
- worktree cleanup の依頼は branch cleanup を意味しない。branch 削除は別確認にする
