---
name: decompose-parent-issue
description: 親 issue と design doc を分解し、既存 subissue を整理して exec plan を作成する
targets: ["*"]
---

## 概要

この skill は、親 issue と design doc を起点に、実装可能な子 task 群へ分解する。

すでに subissue がある場合はそれを前提に整理し、ないものだけを後段で作れる状態まで整える。

成果物は次の 4 つを揃える。

- 子 task 一覧
- 既存 subissue との対応関係と不足分
- 子 task 間の依存 DAG と merge 順
- `docs/exec-plans/active/` の実行計画

この skill 自体は subissue 作成、コード実装、PR 作成までは行わない。必要な子 task を整理し、次段の `create-subissues` または `implement-child-prs` が動ける状態を作るところまでを扱う。

## 入力

最低限、以下を受け取る前提で進める。

- 親 issue 番号または URL
- 正本となる design doc の path
- 対象領域 (`mobile` / `backend` / `ml` / 複数領域)

不足しているものがあれば、勝手に補わずユーザーへ確認する。

## 事前確認

以下を確認する。

1. `gh issue view <parent-issue>` で親 issue のタイトル、本文、ラベル、URL を取得する
2. ルート `AGENTS.md`、`ARCHITECTURE.md`、`docs/WORKFLOW.md` を読む
3. 対象領域の `AGENTS.md`、`ARCHITECTURE.md`、関連 docs を読む
4. design doc を読み、対象範囲、スコープ外、未確定事項、テスト観点を抽出する
5. 既存の `docs/exec-plans/active/` に関連 plan がある場合は重複や衝突を確認する

## 分解の原則

子 task の分解は、ファイル単位ではなく「レビュー可能な責務単位」で行う。

原則:

1. **1 issue 1 目的**: 1 つの子 task は 1 つの成果に絞る
2. **1 issue 1 主 scope**: 可能な限り `[mobile]`、`[backend]`、`[ml]`、`[repo]` の主 scope を混在させない
3. **基盤を先に分ける**: model / contract / service / repository / state / UI のような依存の土台は先に切り出す
4. **同じファイルを触る task は分けすぎない**: 同一ファイルや同一 generated source をまたぐ変更は無理に並列化しない
5. **自動生成物は親 task に含める**: `.g.dart`、`.freezed.dart`、コード生成物は source と同じ子 task に含める
6. **repo 変更は別 issue**: 実装と独立した docs / workflow / skill の変更は `[repo]` として分ける
7. **曖昧仕様は issue 化前に明示する**: design doc にない前提を AI が補わない。必要なら未確定事項として plan に残す
8. **既存 subissue を尊重する**: すでにある subissue は重複作成前提で扱わず、分解結果との対応関係を先に整理する

## 並列化と依存 DAG の決め方

各子 task について、以下を整理する。

- 何を作るか
- どのファイル群を触るか
- 何に依存するか
- どの検証コマンドが必要か

並列化できるのは、以下を満たす組み合わせだけにする。

- 依存関係がない、または前段の出力に待たなくてよい
- 同じファイルを触らない
- 同じ設計判断を共有しなくてよい

次のような組み合わせは原則として並列化しない。

- 同じ model / provider / contract file を編集する task
- 片方の task の API や interface 確定をもう片方が前提にする task
- 同じ generated source を再生成する task

## 子 task ごとに決める内容

各子 task には最低限以下を揃える。

- issue title
- 背景と目的
- 対象範囲
- スコープ外
- 完了条件
- 依存する先行 issue
- 対応する既存 subissue の有無
- 想定ブランチ名 (`123-short-description`)
- 想定検証コマンド
- 参照すべき design doc / exec plan / 仕様 docs

## exec plan の更新

`docs/exec-plans/active/YYYY-MM-DD-*.md` に plan を作成または更新し、少なくとも以下を記載する。

- 親 issue の目的
- design doc へのリンク
- 子 task 一覧
- 既存 subissue との対応関係と不足分
- 依存 DAG
- 並列実装できる組み合わせ
- merge 順
- 各子 task の検証観点
- 未確定事項や他領域依存

既存 plan がある場合は、重複ファイルを増やさず既存 plan に追記する方を優先する。

## ユーザー確認

exec plan を更新する前に、必ず以下をユーザーへ提示する。

- 子 task 一覧
- 各 task の目的と主 scope
- 既存 subissue との対応関係
- 新規 subissue が必要な task 一覧
- 依存関係
- 並列実装できるかどうか
- merge 順

その上で、`この分解内容で exec plan を更新してよいですか？` と確認する。

承認前に `gh issue create` は実行しない。

## 完了条件

以下を満たしたら完了とする。

- 子 task 一覧が整理されている
- 既存 subissue の対応関係と不足分が明確になっている
- exec plan に依存 DAG、merge 順、subissue 対応状況が記録されている
- 各子 task に branch 名案と検証観点が定義されている
- 次に `create-subissues` または `implement-child-prs` を実行できる状態になっている

## 注意事項

- design doc が存在しない、または正本が不明な場合は止まってユーザーへ確認する
- 単一領域 task では、その領域の編集範囲を越える子 task を作らない
- 親 issue が大きくても、 merge できないほど細かく分割しすぎない
- 実装順が設計に強く依存する場合は、無理に並列化せず DAG を優先する
- この skill は subissue 作成、branch 作成、worktree 作成、PR 作成、review 対応は扱わない。必要なら次に `create-subissues` または `implement-child-prs` を使う
