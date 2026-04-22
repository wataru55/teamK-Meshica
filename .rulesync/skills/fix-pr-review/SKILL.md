---
name: fix-pr-review
description: PR の人間 review と AI review を集約し、修正、返信、thread resolve まで進める
targets: ["*"]
---

## 概要

この skill は、対象 PR に付いた review を集約し、必要な修正を行い、ユーザー承認後に commit / push / PR 返信 / thread resolve まで進める。

review の扱いは次の通りとする。

- **人間 review**: 全件対応対象。`スキップ推奨` は作らない
- **AI review**: 既存 `fix-ai-review` と同じ基準で triage する

この skill は、PR を merge しない。

## 対象 PR の決め方

対象 PR が明示されていない場合は、現在の branch に紐づく PR を対象にする。

PR 番号、URL、head branch などで対象が明示されている場合は、それを現在の branch より優先する。

`implement-child-prs` から続けて呼ばれ、作成済み PR 一覧が渡されている場合は、その一覧を初期候補として現在の branch 規則より優先する。

対象 PR が未指定で、現在の branch に紐づく PR も見つからない場合は、そこで止まってユーザーへ確認する。
このとき、他の open PR から勝手に推測して選ばない。

対象 PR が確定するまでは、現在の作業状態と repo 情報の確認までに止める。
対象 PR に依存する事前確認、review 収集、worktree 準備、修正には進まない。
ここでいう `repo 情報` は、`gh repo view` で取れる repo 単位の情報を指す。

確認文には少なくとも次のいずれかを含める。

- `PR番号 / URL を指定してもらう`
- `対象 branch を指定してもらう`
- `今回は対象PRなしとして終了する`

複数 PR を扱える状態なら、`question` tool で対象を確認する。

推奨する選択肢:

- `現在のPRのみ` - 現在の branch に紐づく PR が対象確定しているときだけ使う
- `全PR` - この実行での初期候補をすべて対象にする。初期候補が渡されている場合はその候補集合を指し、repo 上の全 open PR には広げない
- `PRを選んで実行` - 初期候補や open PR から対象を 1 つ選ぶ

`現在のPRのみ` が使えない状況では、この選択肢を無理に出さず、候補 PR 番号 / URL の個別選択や `今回は対象PRなしとして終了する` に置き換えてよい。

`implement-child-prs` から続けて呼ばれた場合は、そのときに作成した PR 一覧を初期候補にする。

## 事前確認

以下を確認する。

1. `git status`、`git branch --show-current`、`git worktree list` を確認する
2. `gh repo view` で repo 情報を取得する
3. 対象 PR が解決したら `gh pr view` で PR 情報を取得する
4. 対象 PR の head branch と base branch を確認する
5. 対象 branch の worktree がなければ作成または再利用する
6. ルート docs と対象領域 docs を読む
7. 変更内容に関連する design doc / exec plan / 仕様 docs を読む

`gh pr view` は対象 PR が解決した後に実行する。
明示された PR 番号や URL がある場合は `gh pr view <target>` を使い、現在の branch を対象にすると確定している場合だけ引数なしの `gh pr view` を使ってよい。

対象 branch の worktree に想定外の未コミット変更があり、今回の review 対応と衝突しそうな場合は、編集前にユーザーへ確認する。

## review の収集

対象 PR について、少なくとも以下を収集する。

- inline review comments
- review summary
- issue comments
- review thread の resolved / unresolved 状態

GitHub API 取得の原則:

- 差分と概要把握には `gh pr diff` と `gh pr view` を使う
- review thread の取得や reply / resolve には `gh api graphql` を使ってよい
- thread reply API が使えない comment は、PR 本体コメントで補足する fallback を持つ

## reviewer の判定

### AI review

既存 `fix-ai-review` と同じ reviewer を対象にする。

- Codex: `chatgpt-codex-connector[bot]`
- Claude: `github-actions[bot]` が `Run PR Review (Claude)` ラベル付き PR に付けた comment

AI review の対応要否判断は `.rulesync/skills/fix-ai-review/SKILL.md` に揃える。

### 人間 review

以下を人間 review として扱う。

- PR author 以外の人間 reviewer の review summary
- PR author 以外の人間 reviewer の inline comment
- PR author 以外の人間 reviewer の issue comment

通常の CI bot や通知 bot は対象外にする。判断に迷う bot comment はユーザーへ確認する。

`LGTM`、承認、感想、謝辞だけで具体的な懸念や依頼がない人間 review は `指摘なし` として扱う。
これは収集結果には含めるが、後段の `修正対応` / `説明対応` / `要ユーザー確認` には無理に分類しない。

## 指摘の分類

### 人間 review

具体的な懸念、修正依頼、質問が含まれる人間 review 指摘は必ず次のいずれかへ分類する。

- `修正対応`: コード、テスト、docs を修正して応える
- `説明対応`: 振る舞いは変えず、理由や制約を返信で明確化して応える
- `要ユーザー確認`: 仕様変更、スコープ変更、複数の正解があり勝手に決められない

人間 review の指摘については `スキップ推奨` を作らない。
`指摘なし` の人間 review は、収集結果に残したうえで追加対応不要としてよい。

### AI review

AI review は既存 `fix-ai-review` に合わせて次へ分類する。

- `対応推奨`
- `要確認`
- `スキップ推奨`

同じ論点を人間 review と AI review が重複して指摘している場合は、人間 review 側を主として扱う。

## 修正の実施

分類結果に従って、必要な修正を対象 branch の worktree で行う。

原則:

- 人間 review の指摘には全件に対して、少なくとも修正または説明を用意する
- `要ユーザー確認` は勝手に決めず、そこだけ止まって確認する
- generated file への指摘は source of truth を修正し、必要なら再生成する
- 既存の unrelated changes は巻き込まない

修正後は、対象領域 docs に従って必要な検証を行う。

## ユーザー確認

修正と検証が終わったら、commit / push の前に必ずユーザーへ確認する。

提示内容には少なくとも以下を含める。

- どの review 指摘にどう対応したか
- 変更ファイル
- 実行した検証と結果
- まだ判断待ちの論点
- thread reply / resolve の予定

確認文は次を基本とする。

`以下の review 指摘に対応し、検証も通りました。この修正内容で問題なければ commit / push し、PR 返信と thread resolve まで進めます。進めてよいですか？`

ユーザー承認前に、`commit`、`push`、`PR 返信`、`thread resolve` をしてはいけない。

## 承認後の commit / push

ユーザー承認後、対象 branch ごとに以下を行う。

1. `create-commit` skill を使って review 対応分をコミットする
2. remote へ push する

複数 branch を扱う場合は、branch ごとに順番に行う。

## PR 返信と thread resolve

push 完了後、各 review 指摘へ返信する。

返信の原則:

- 何を直したか、またはなぜ現状維持かを短く明示する
- 人間 review の指摘には全件返信する
- `指摘なし` の人間 review は返信必須ではないが、必要なら PR 本体コメントでまとめて謝意を示してよい
- AI review も対応したものには返信する
- thread reply が使えない場合は、PR 本体コメントで補足し、対象 comment を参照する

thread resolve の原則:

- 修正が branch に反映され、返信も付いた thread は resolve してよい
- 説明のみで閉じられる論点は、返信で十分に意図が伝わる場合のみ resolve してよい
- `要ユーザー確認` や追加議論が必要な論点は resolve しない

## レビューがまだない場合

Codex / Claude / 人間 reviewer いずれの review も見つからない場合は、その旨を伝えて終了する。

その場合でも、勝手に commit や push はしない。

## 完了条件

以下を満たしたら完了とする。

- 対象 PR の review が収集されている
- 人間 review の指摘は全件に対して修正、説明、またはユーザー確認の形で扱われている
- 必要な修正がローカルで実施され、検証済みである
- ユーザー承認後に commit / push が完了している
- 返信すべき review に返信されている
- resolve すべき thread が resolve されている

## 注意事項

- 人間 review の指摘は全件対応対象であり、`スキップ推奨` にはしない
- AI review の triage 基準は `fix-ai-review` に合わせる
- ユーザー承認前はローカル修正と検証までに止める
- PR author 自身の補足コメントは review 指摘として数えない
- 返信や resolve が API 制約で難しい場合は、失敗した理由と fallback をユーザーへ共有する
- この skill は merge、ready 化、base 変更は扱わない。必要なら別途ユーザー確認を取る
