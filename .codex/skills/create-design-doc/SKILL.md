---
name: create-design-doc
description: feature の design doc と exec plan を新規作成する
---
## 概要

この skill は、指定された feature について、対象領域の `docs/design-doc/<feature>.md` と、対応する `docs/exec-plans/active/YYYY-MM-DD-<slug>.md` をセットで新規作成する。

成果物は次の 3 つを揃える。

- `<領域>/docs/design-doc/<feature>.md`（例: `mobile/docs/design-doc/home.md`）
- `docs/exec-plans/active/YYYY-MM-DD-<slug>.md`
- 対象領域 README の design doc 一覧への追記

この skill の終了条件は **design doc + exec plan + README 追記まで** に固定する。
commit、push、PR 作成、子 task 分解、実装は扱わない。必要なら後段の `create-commit` / `create-pr` / `decompose-parent-issue` / `create-subissues` / `implement-child-prs` を案内する。

## 入力

最低限、以下を受け取る前提で進める。

- 親 issue 番号または URL
- feature 名（英小文字 slug、例: `home` / `matchmaking-mvp`）
- 対象領域 (`mobile` / `backend` / `ml`)
- 既存 UI 実装の有無と、あれば参照 path
- 該当する proto / product-spec があれば path

不足しているものがあれば、勝手に補わずユーザーへ確認する。

## 事前確認

以下を確認する。

1. `gh issue view <parent-issue>` で親 issue のタイトル、本文、ラベル、URL を取得する
2. ルート `AGENTS.md`、`ARCHITECTURE.md`、`docs/WORKFLOW.md` を読む
3. 対象領域の `AGENTS.md`、`ARCHITECTURE.md`、`docs/README.md` を読む
4. mobile の場合は `mobile/docs/rules/`、`mobile/docs/reference/DESIGN.md`、`mobile/docs/reference/feature_template.md` も読む
5. `docs/MVP_SCOPE.md`、`docs/product-specs/`、関連 proto を読む
6. `docs/exec-plans/active/` と `docs/exec-plans/completed/` に同系統の plan がないか確認する
7. 近い既存 design doc（例: `mobile/docs/design-doc/profile.md`、`matchmaking-mvp.md`）を 1〜2 本読み、章立てとトーンを揃える
8. 既存 UI 実装があれば配置と主要 widget、ハードコード値（固定文言など）を把握する

## design doc の原則

- 配置: 対象領域に従う（mobile なら `mobile/docs/design-doc/<feature>.md`）
- 雛形: `mobile/docs/reference/feature_template.md` の 1〜9 章を骨格とする
- 必須章（`mobile/docs/README.md` の `feature doc の最低ライン` 準拠）
  - `6. 画面一覧`
  - `7. ユーザージャーニー`
  - `8. 画面・状態`（loading / success / failure / empty を網羅）
  - `10. backend への依存`
  - `12. テスト観点`
- 任意章（feature の性質に応じて追加）
  - ドメインモデル
  - proto ギャップ / 不足フィールド
  - マッピング方針
  - 追加ファイル（レイヤごとの配置）
  - 実装方針
  - 今回やらないこと
  - エージェントに渡す指示の骨子
- 既存 UI 実装がある場合は、冒頭で「見た目の新規構築はスコープ外」と明記する
- 関連 feature doc との責務分離を冒頭で宣言する（例: ホームとマッチメイキング参加後の境界）
- 冒頭に Status（`Draft` / `Accepted` など）、関連 issue 番号、対応する exec plan の path を明記する
- 長さ目安は 300 行以内にとどめ、越えそうなら「仕様」と「進捗・未確定・実施手順」を仕分け、後者は exec plan へ寄せる

## exec plan の原則

- 配置: `docs/exec-plans/active/YYYY-MM-DD-<slug>.md`
- 雛形: `docs/exec-plans/active/2026-04-20-mobile-profile-domain-repository-api-service.md` と `2026-04-17-mobile-profile-design-doc.md` の構成に倣う
- 必須章
  - 目的
  - 対象範囲
  - スコープ外
  - 前提
  - issue 対応範囲（親 issue と、今回 / 後続の子 issue の有無）
  - 実施ステップ
  - 検証観点
  - 未確定事項
  - 進捗メモ
- 進捗、未確定事項、実施ステップ、検収条件的な検証観点は design doc に書かず exec plan に集約する
- 既存 active plan に同系統のものがあれば新設せず追記を優先する

## 役割分担ルール

design doc と exec plan の責務を次のように分ける。

- design doc は **仕様の正本**
  - 画面、状態、ドメイン、契約、責務境界、テスト観点など、時間軸に依存しないもの
- exec plan は **可動部**
  - 進捗、未確定事項、実施ステップ、issue 対応状況、他領域依存、検収条件
- 両者の冒頭で相互参照を張る
  - design doc 冒頭に exec plan の path
  - exec plan 冒頭に design doc の path
- 役割が混ざり始めたら手を止めて仕分けし直す

## README への反映

- mobile なら `mobile/docs/README.md` の `機能ごとの design doc` 表と、必要なら `置くべき内容（ステータス）` 表の WIP 欄に追記する
- 他領域でも同様の一覧があれば追記する
- feature doc の最低ライン記述と整合しない構成にしない

## ユーザー確認

file 作成前に、必ず以下をユーザーへ提示する。

- feature 名、親 issue、対象領域
- design doc の想定章構成（必須章 + 追加する任意章）
- exec plan の想定章構成
- 既存 active plan との重複有無と、新設か追記か

その上で、`この内容で design doc と exec plan を作成してよいですか？` と確認する。

承認前に file を作成しない。

## 実施ステップ

1. 事前確認を行い、未整備の正本がないか把握する
2. design doc と exec plan の章構成をユーザー確認で承認する
3. design doc を書く（必須章を先に埋め、任意章を追加する）
4. exec plan を作成するか、既存 active plan に追記する
5. 対象領域 README の design doc 一覧を更新する
6. 長さ目安を越えていたら、進捗・未確定・実施手順を exec plan へ寄せる圧縮を行う
7. design doc と exec plan を相互リンクさせる

## 完了条件

以下を満たしたら完了とする。

- `<領域>/docs/design-doc/<feature>.md` が存在し、必須章を満たしている
- `docs/exec-plans/active/YYYY-MM-DD-<slug>.md` が存在し、必須章を満たし、design doc を相互参照している
- 対象領域 README の design doc 一覧に追記されている
- commit、push、PR 作成、子 task 分解は行っていない

## 注意事項

- 正本不明な仕様は AI が補わず、design doc ではなく exec plan の `未確定事項` に残す
- 既存 UI 実装がある場合は見た目を作り直さず、state、契約、遷移の定義に話を絞る
- design doc と exec plan の役割が混ざり始めたら手を止めて仕分けし直す
- 対象領域の編集境界を越えない（mobile task なら `mobile/` 配下と共有 `docs/` のみ）
- この skill は branch 作成、worktree 作成、commit、PR 作成、子 task 分解、実装は扱わない。必要なら次に `create-commit` / `create-pr` / `decompose-parent-issue` / `create-subissues` / `implement-child-prs` を使う
