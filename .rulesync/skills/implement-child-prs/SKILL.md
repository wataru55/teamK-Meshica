---
name: implement-child-prs
description: 親 issue から分解した子 task を選択し、並列実装して PR 作成まで進める
targets: ["*"]
---

## 概要

この skill は、`decompose-parent-issue` で整理された子 task / 依存 DAG / exec plan を前提に、今回どの子 task まで進めるかをユーザーへ確認した上で、並列実装から PR 作成まで進める。

実装対象になる subissue が不足している場合は、この skill で補わず `create-subissues` を使う。

この skill の終了条件は **PR 作成まで** に固定する。
merge や release は扱わない。

PR 作成後は、`fix-pr-review` を続けて実行するかどうかをユーザーへ確認する。

## 前提条件

以下が揃っていることを前提にする。

- `decompose-parent-issue` 実行済み、または同等の分解結果が docs に記録されている
- 親 issue に対する exec plan が `docs/exec-plans/active/` にある
- 実装対象候補の subissue 一覧と依存関係が docs または issue 本文に記録されている

いずれかが欠けている場合は、そのまま実装に進まない。

- 分解結果自体がない場合は、先に `decompose-parent-issue` を使うよう案内して終了する
- 分解結果はあるが subissue が不足している場合は、`create-subissues` を使うよう案内して終了する

## 開始前確認

最初に、対話で必ず次を確認する。

`この親 issue について「decompose-parent-issue」は実行済みですか？`

推奨する選択肢:

- `実行済み`
- `未実行`
- `わからない`

`未実行` または `わからない` が選ばれた場合は、そのまま実装に進まない。

- 子 task の分解が未整理なら `decompose-parent-issue` を案内して終了する
- 分解結果はあるが subissue が不足しているなら `create-subissues` を案内して終了する

## 事前確認

以下を確認する。

1. `git status` と `git worktree list` で現在の worktree 状態を確認する
2. 親 issue、subissue、exec plan、design doc を読む
3. ルート `AGENTS.md`、`ARCHITECTURE.md`、`docs/WORKFLOW.md` を読む
4. 対象領域の `AGENTS.md`、`ARCHITECTURE.md`、関連 docs を読む
5. 各子 issue の依存関係、想定ブランチ名、検証コマンドを確認する

## 実行範囲の確認

実装を始める前に、必ず今回どの子 task まで進めるかをユーザーへ確認する。

最初に、子 task 一覧を短く提示する。
各 task には、少なくとも以下を添える。

- issue 番号とタイトル
- 主 scope
- 依存先
- 今すぐ着手可能かどうか

その上で、対話で実行範囲を確認する。

推奨する選択肢:

- `全子タスク`
- `今すぐ着手可能なもの全部`
- `先頭から N 個`
- 子 task 個別選択

`先頭から N 個` が選ばれた場合は、N を追加で確認する。

未解決依存を持つ task が選ばれた場合は、続けて次を確認する。

- `依存 task も今回含める`
- `依存未解決の task は今回外す`

ユーザー未確認のまま全子 task を自動実行しない。

## 並列化ルール

以下を満たす task だけを並列実装する。

- 依存関係がない
- 同じファイルを触らない
- 同じ generated source を再生成しない
- 共通の設計判断が未確定でない

次に当てはまる場合は、同時に走らせず順番に進める。

- 同一 file / provider / interface / proto に変更が集まる
- 片方が先に model や API 契約を確定しないと進められない
- 同じ branch を共有する

## worktree と branch の扱い

選ばれた子 issue ごとに、専用 branch と専用 worktree を用意する。

手順:

1. `git worktree list` を見て、同じ child issue / branch 用の既存 worktree があれば再利用する
2. worktree がなければ、既存の repo 運用に合わせた配置先を決める
3. worktree 配置先が判断できない場合は、ユーザーへ確認する
4. branch 名は issue 番号先頭の `123-short-description` 形式にする

base branch の決め方:

- 依存先の子 issue が今回の実行対象外で、すでに merge 済みなら共通 base (`develop` など) から切る
- 依存先の子 issue も今回実装し、まだ未 merge なら依存 branch を base にした stacked branch にする

## 実装の進め方

独立して走らせられる子 task については、利用可能な subagent dispatch 機能を使って並列に実装する。

subagent dispatch が使えない環境では、同じ分割方針のまま親 agent が task ごとに専用 worktree で順番に進める。
この場合でも、未確認の task を勝手に追加しない。

subagent には最低限以下を渡す。

- 担当する child issue 番号と URL
- worktree path
- base branch
- 参照すべき design doc / exec plan / 領域 docs
- 対象範囲とスコープ外
- 想定ファイルと acceptance criteria
- 実行すべき検証コマンド

subagent への指示では、次を明示する。

- 担当 worktree 以外を編集しない
- 他 task の branch や file を触らない
- 実装とローカル検証までを行う
- commit / push / PR 作成は親 agent に引き渡す
- 変更ファイル、実行した検証、残課題を最後に返す

依存のある task は、前段 task の実装結果が揃ってから次を起動する。
親 agent が順番に進める場合も同じ依存順を守る。

## 親 agent による最終確認

subagent 完了後、親 agent は各 worktree で次を確認する。

1. `git status` と `git diff` で変更内容を確認する
2. 想定外の差分が混ざっていないかを確認する
3. 必要なら追加の軽微な修正を行う
4. task ごとの検証結果を再確認する

## コミットと PR 作成

各子 task が妥当と判断できたら、branch ごとに以下を行う。

1. `create-commit` skill を使って、その branch の差分だけをコミットする
2. branch を remote へ push する
3. `create-pr` skill を使って PR を作成する

PR 作成時の原則:

- ベースブランチは依存 DAG に従う
- stacked PR になる場合は、依存 branch を base にする
- PR 本文には親 issue と child issue の両方を記載する
- PR ごとの scope と目的を混ぜない

複数 PR を作成した場合は、最後に以下をまとめて返す。

- PR URL 一覧
- 依存関係
- merge 順
- 追加で review 待ちかどうか

## PR 作成後の確認

PR 作成が終わったら、必ずユーザーへ次を確認する。

`作成した PR に対して「fix-pr-review」を続けて実行しますか？`

推奨する選択肢:

- `全PRに対して実行`
- `PRを選んで実行`
- `今回はここで終了`

ユーザーが希望した場合のみ、`fix-pr-review` を実行する。
自動では進めない。

## 完了条件

以下を満たしたら完了とする。

- ユーザーが選んだ子 task だけが対象になっている
- 対象 task ごとに branch / worktree が分かれている
- 必要な検証が通っている
- 子 task ごとの commit が作られている
- 子 task ごとの PR が作られている
- PR URL と依存関係がユーザーへ共有されている

## 注意事項

- この skill の終了条件は PR 作成までに固定する。merge はしない
- 実装範囲の確認なしに、分解済みの全 task を走らせない
- worktree 共有や同一 branch の並列編集はしない
- 単一領域 task では対象領域外を編集しない
- 依存解決が曖昧な stacked PR は無理に進めず、ユーザーへ確認する
- review 修正は別 skill として扱う。必要なら最後に `fix-pr-review` へ接続する
