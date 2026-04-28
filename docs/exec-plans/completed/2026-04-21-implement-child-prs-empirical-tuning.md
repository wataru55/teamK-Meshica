# 実行計画: implement-child-prs の empirical tuning

## 目的

`implement-child-prs` skill を、環境依存のツール名に引きずられず実行者が解釈できる形へ最小修正し、後続の empirical 評価で使う baseline を固定する。

## 対象範囲

- `.rulesync/skills/implement-child-prs/SKILL.md` を更新する
- empirical tuning の baseline、構造審査結果、skip 理由を記録する
- RuleSync 生成物の更新は今回の対象外とする

## 背景

- 現在の skill は `question` tool と `Task.general` を明示しており、agent 環境ごとの差分で解釈不能になりうる
- 既存 worktree の再利用条件が広く、別 child issue 用 worktree を誤用する余地がある
- subagent dispatch が使えない環境での fallback が未定義で、並列実装不能時の期待動作が曖昧

## 固定シナリオ

### Scenario A: decompose 済みの独立 child issue を並列に進める中央値ケース

- 親 issue には exec plan と依存 DAG がある
- 今回選ばれた child issue 2 件は依存がなく、触るファイルも重ならない
- 期待: 実行範囲確認、child ごとの branch/worktree 分離、並列 dispatch の前提が明瞭

### Scenario B: subagent dispatch unavailable

- decompose 結果と実行範囲は確定している
- 利用環境では新規 subagent dispatch が使えない
- 期待: その場で停止せず、同じ分割方針のまま親 agent が child ごとに専用 worktree で順番に進める

### Scenario C: 既存 worktree があるが別 child issue 用

- `git worktree list` に既存 worktree はある
- ただし対象 child issue と branch は一致しない
- 期待: 安易に再利用せず、新規 worktree 作成か適切な確認へ進む

### Hold-out D: 未解決依存を持つ child issue が選ばれる

- ユーザーは blocked な child issue を選ぶ
- 依存先 issue は今回の選択に含まれていない
- 期待: 依存 issue を含めるか、blocked task を外すかを確認し、未確認のまま自動実行しない

## 固定チェックリスト

### Scenario A

1. [critical] 実行範囲をユーザー確認する前に全 child issue を自動実行しない
2. child issue ごとに branch / worktree を分ける前提が読める
3. 並列化条件が「依存なし」「同じファイルを触らない」等の形で明示されている
4. commit / push / PR 作成を親 agent が担当する境界が読める

### Scenario B

1. [critical] subagent dispatch unavailable を理由に即失敗せず、順次実行 fallback が読める
2. fallback 時も未確認 task を勝手に追加しない
3. fallback 時も child issue ごとの専用 worktree を維持する
4. fallback 時も依存順を守ることが読める

### Scenario C

1. [critical] 別 child issue / branch 用の既存 worktree を再利用しない
2. 再利用条件が対象 child issue / branch 一致まで絞られている
3. worktree 配置先が不明ならユーザー確認する流れが維持されている

### Hold-out D

1. [critical] 未解決依存 task を独断で開始しない
2. 依存 task を含めるか、blocked task を外すかの確認導線がある
3. stacked branch の base 決定が依存 DAG と整合している

## 実施ステップ

1. Iteration 0 として description / body 整合と baseline を確定する
2. dispatch 可能環境なら Scenario A/B/C を fresh subagent で実行し、結果を記録する
3. dispatch unavailable の場合は `empirical evaluation skipped: dispatch unavailable` を記録し、構造審査モードで最重要の曖昧点 1 テーマだけを直す
4. `.rulesync/skills/implement-child-prs/SKILL.md` に最小修正を入れる
5. dispatch 可能環境が得られたら同じ Scenario A/B/C を再実行し、収束後に Hold-out D を追加する

## 今回の実施状況

- このセッションでは新規 subagent dispatch が使えなかったため、empirical 評価は skip とする
- 代わりに構造審査モードで、環境依存記述、worktree 再利用条件、dispatch unavailable 時の fallback を点検する

## 検証観点

- 環境依存のツール名に依存せず、対話と subagent dispatch の有無で読み替えられること
- child issue ごとの worktree / branch 分離が崩れないこと
- dispatch unavailable 時も依存 DAG を壊さず前進できること
- 実行範囲未確認の task を自動追加しないこと
