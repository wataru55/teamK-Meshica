---
name: create-subissues
description: 親 issue と分解結果をもとに不足している subissue を作成する
targets: ["*"]
---

## 概要

この skill は、`decompose-parent-issue` で整理した子 task / 依存 DAG / exec plan をもとに、不足している subissue だけを作成する。

すでに subissue がある場合は再利用し、重複作成はしない。

成果物は次の 2 つを揃える。

- 子 task と subissue の対応関係
- issue 番号と URL を反映した exec plan

この skill 自体はコード実装や PR 作成までは行わない。必要な subissue を揃え、次段の `implement-child-prs` が動ける状態を作るところまでを扱う。

## 入力

最低限、以下を受け取る前提で進める。

- 親 issue 番号または URL
- `decompose-parent-issue` の結果が記録された exec plan や docs の path
- 対象領域 (`mobile` / `backend` / `ml` / 複数領域)

不足しているものがあれば、勝手に補わずユーザーへ確認する。
`exec plan や docs の path` だけでは更新先の exec plan が特定できない場合も、`gh issue create` の前にユーザーへ確認する。

## 前提条件

以下を満たしていることを前提にする。

- `decompose-parent-issue` 実行済み、または同等の子 task 分解結果が docs に記録されている
- 子 task ごとの目的、依存関係、完了条件が読める

ここでいう `同等の子 task 分解結果` には、少なくとも child task 一覧、依存関係、完了条件が読める docs / exec plan を含む。
親 issue 本文の断片的な記述だけでは足りない。
これがない場合は、先に `decompose-parent-issue` を使うよう案内して終了する。
この場合、親 issue の基本情報確認を超えて、重複候補調査や exec plan 更新判断には進まない。

## 事前確認

以下を確認する。

1. `gh issue view <parent-issue>` で親 issue のタイトル、本文、ラベル、URL を取得する
2. ルート `AGENTS.md`、`ARCHITECTURE.md`、`docs/WORKFLOW.md` を読む
3. 対象領域の `AGENTS.md`、`ARCHITECTURE.md`、関連 docs を読む
4. exec plan と design doc を読み、子 task 一覧、依存 DAG、検証観点を確認する
5. 既存 subissue がないか、親 issue 本文、exec plan、関連 issue 一覧を見て重複候補を確認する

## 既存 subissue の扱い

各子 task について、必ず次のいずれかに分類する。

- `既存 subissue を再利用`
- `不足しているので新規作成`
- `情報不足で要確認`

既存 subissue がある場合は、番号、URL、タイトル、親 issue との対応、対象範囲、完了条件、依存先が分解内容と整合するかを確認する。
タイトルが近いだけでは再利用しない。
少なくとも `親 issue との対応` `対象範囲` `完了条件` `依存先` が矛盾しないと読める場合だけ `既存 subissue を再利用` に分類する。
`既存 subissue を再利用` に分類できるのは、対応する GitHub issue の番号と URL を特定できる場合だけとする。
design doc やコードなどの成果物がすでに存在していても、それだけでは `既存 subissue` と見なさず、対応 issue が不明なら `情報不足で要確認` に分類する。
成果物はあるが対応する GitHub issue が無い child task も、勝手に retroactive な tracking issue を作らず `情報不足で要確認` に分類してユーザーへ確認する。
これが読み切れない既存 issue 候補は `情報不足で要確認` に分類し、勝手に再利用・新規作成・上書きしない。

## ユーザー確認

`gh issue create` を実行する前に、必ず以下をユーザーへ提示する。

- 子 task 一覧
- 既存 subissue と再利用方針
- 新規作成が必要な subissue 一覧
- 依存関係
- exec plan へどう反映するか

その上で、`この内容で不足している subissue を作成してよいですか？` と確認する。

承認前に `gh issue create` は実行しない。
更新先の exec plan path が未確定なままでも `gh issue create` は実行しない。

## subissue の作成

承認後、`gh issue create` で不足分だけを作成する。

方針:

- 親 issue URL を本文へ入れる
- design doc と exec plan の path を本文へ入れる
- 対象範囲、スコープ外、完了条件、依存 issue を本文へ明記する
- 親 issue の領域ラベルや種別ラベルは妥当なものを引き継ぐ
- 作成後に issue 番号と URL を exec plan へ反映する

GitHub 上の subissue 関係を明示できる repo 運用がある場合はそれに従う。
repo ルールや CLI 制約で明示できない場合でも、少なくとも親 issue URL と依存関係を本文と exec plan に残す。

## 完了条件

以下を満たしたら完了とする。

- 必要な各子 task に対して、既存または新規の subissue が対応付いている
- 重複 issue を作っていない
- exec plan に child issue 番号、URL、依存 DAG が反映されている
- 次に `implement-child-prs` を実行できる状態になっている

## 注意事項

- 分解結果が曖昧なら、そのまま issue を増やさず `decompose-parent-issue` に戻る
- 既存 subissue がある前提を常に考慮し、重複作成を避ける
- この skill は branch 作成、worktree 作成、PR 作成、review 対応は扱わない。必要なら次に `implement-child-prs` を使う
