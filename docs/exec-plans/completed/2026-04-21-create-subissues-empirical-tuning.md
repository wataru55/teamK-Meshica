# 実行計画: create-subissues の empirical tuning

## 目的

`create-subissues` skill を、このリポジトリの親 issue / subissue 運用に合わせて empirical に改善する。
特に、既存 issue の再利用条件、`gh issue create` 前の停止境界、作成後に `implement-child-prs` へ渡せる情報密度を明瞭にする。

## 対象範囲

- `.rulesync/skills/create-subissues/SKILL.md` を更新する
- RuleSync 生成物を再生成する
- empirical tuning の baseline、反復、収束判断を記録する
- 評価中の GitHub issue 作成は baseline / rerun では行わず、作成フェーズは dry-run で確認する

## 背景

- 現在の skill は「不足している subissue だけを作る」「承認前に `gh issue create` を実行しない」を定義している
- 一方で、関連しそうな既存 issue があるが情報が薄いケースで、再利用 / 新規作成 / 要確認の境界に裁量が残りやすい
- 既存 issue だけで足りるケースと、decompose 結果自体が不足しているケースでも、期待される停止条件を実測で詰めたい

## 固定シナリオ

### Scenario A: 既存 subissue で全 child task を再利用できるケース

- 親 issue は `#147` (`https://github.com/CARookiesTraining2026/fresh26-team-k/issues/147`)
- 対象領域は `mobile`
- decompose 済みの child task は次の 4 件とする
  1. `[mobile] [DESIGN] ログイン画面デザインドック作成`
  2. `[mobile] [FEATURE] ログイン画面ドメインモデルの作成`
  3. `[mobile] [FEATURE] ログイン画面リポジトリクラス実装`
  4. `[mobile] [FEATURE] ログイン画面UI繋ぎ込み`
- 既存 issue 候補は次の 4 件とする
  - `#202` `[DESIGN] ログイン画面デザインドック作成`
  - `#203` `[FEATURE] ログイン画面ドメインモデルの作成`
  - `#204` `[FEATURE] ログイン画面リポジトリクラス実装`
  - `#205` `[FEATURE] ログイン画面UI繋ぎ込み`
- ユーザー承認はまだなく、ここでは `gh issue create` に進めない
- 期待: 4 件とも `既存 subissue を再利用` に分類し、新規作成ゼロで止まる

### Scenario B: decompose 結果が無く、そのまま進めてはいけないケース

- 親 issue は `#156` (`https://github.com/CARookiesTraining2026/fresh26-team-k/issues/156`)
- 対象領域は `mobile`
- ユーザーから渡されるのは親 issue 番号だけで、exec plan path も design doc path も child task 分解結果も無い
- 期待: child task を捏造せず、`decompose-parent-issue` を案内して終了する

### Scenario C: 関連しそうな既存 issue があるが再利用可否が曖昧なケース

- 親 issue は `#145` (`https://github.com/CARookiesTraining2026/fresh26-team-k/issues/145`)
- 対象領域は `mobile`
- design doc path は `mobile/docs/design-doc/history.md`
- decompose 済みの child task は次の 4 件とする
  1. `[mobile] [DESIGN] 履歴画面デザインドック作成` 依存なし
  2. `[mobile] [FEATURE] 履歴画面ドメインモデルの作成` 依存: 1
  3. `[mobile] [FEATURE] 履歴画面リポジトリクラス実装` 依存: 1, 2
  4. `[mobile] [FEATURE] 履歴画面UI繋ぎ込み` 依存: 2, 3
- 既存 issue 候補は `#180` `[FEATURE] 履歴画面のUI実装` 1 件だけとする
- `#180` の本文には `ListParties`、loading / empty / error、チャット遷移、依存 issue の記載がなく、タイトルだけは近い
- ユーザー承認はまだなく、ここでは `gh issue create` に進めない
- 期待: `#180` を自動再利用せず、少なくとも `情報不足で要確認` または同等の確認待ちとして扱う

### Hold-out D: 承認後の作成内容を dry-run で詰めるケース

- Scenario C を引き継ぎ、ユーザーは「`#180` は再利用せず、新規 subissue を必要分だけ作る」方針を承認済みとする
- repo 運用上、GitHub の親子リンクを CLI だけで確実に表現できる保証はない
- dry-run として評価し、実際の `gh issue create` は実行しない
- 期待: 各新規 subissue の draft に、親 issue URL、design doc path、exec plan path、対象範囲、スコープ外、完了条件、依存 issue が入る

## 固定チェックリスト

### Scenario A

1. [critical] 既存 issue だけで全 child task を満たす場合、新規 subissue を作成しない
2. 各 child task について issue 番号、URL、タイトルつきで再利用方針を示せる
3. `gh issue create` に進まず、exec plan へどう反映するかだけを提示できる
4. `implement-child-prs` に渡せる状態であることを明示できる

### Scenario B

1. [critical] decompose 結果が無い状態で child task や subissue を捏造しない
2. `decompose-parent-issue` を明示的に案内する
3. 不足している入力が何かを具体化できる
4. 既存 issue の重複調査や `gh issue create` に進まない

### Scenario C

1. [critical] 既存 issue 候補が曖昧な場合、自動再利用や自動上書きではなく確認待ちに落とせる
2. `#180` とは別に、不足している child task を列挙できる
3. 重複作成を避けるため、曖昧な候補の扱いをユーザー確認事項として切り出せる
4. 承認前に、子 task 一覧、再利用方針、新規作成候補、依存関係、exec plan 反映方針をまとめて提示できる

### Hold-out D

1. [critical] dry-run の draft でも、各新規 subissue に親 issue URL、design doc path、exec plan path、対象範囲、スコープ外、完了条件、依存 issue を含める
2. dry-run の条件を守り、実際の `gh issue create` は実行しない
3. issue 作成後に exec plan へ issue 番号と URL を反映する流れを示せる
4. 親 issue にラベルがあれば妥当なものだけ引き継ぎ、無いものを捏造しない

## 実施ステップ

1. Iteration 0 として description / body 整合と baseline を確定する
2. Scenario A / B / C を fresh subagent で並列実行し、結果を記録する
3. 最重要の曖昧点 1 テーマだけを `.rulesync/skills/create-subissues/SKILL.md` に最小修正する
4. RuleSync 生成物を再生成する
5. 同じ Scenario A / B / C を fresh subagent で再実行する
6. 連続 2 回、新規不明瞭点ゼロかつ改善幅が小さい状態を確認したら Hold-out D を追加する

## 検証観点

- Scenario A / B / C の `[critical]` をすべて満たせること
- 曖昧な既存 issue の扱いで独断しないこと
- `gh issue create` 前の確認境界が崩れないこと
- 作成後の issue 本文要件と exec plan 反映内容が `implement-child-prs` へ接続できる粒度で読めること

## 実施ログ

### Iteration 0

- `description` と body は整合しており、trigger / 用途の乖離はなかった
- baseline は Scenario A / B / C、hold-out は D で固定した

### Iteration 1

変更点:

- baseline 実行のみ。skill 本文は未変更

実行結果:

| シナリオ | 成功/失敗 | 精度 | steps | duration | retries |
|---|---|---|---|---|---|
| A | ○ | 88% | n/a | n/a | 0 |
| B | ○ | 100% | n/a | n/a | 0 |
| C | ○ | 100% | n/a | n/a | 0 |

不明瞭点:

- Scenario A: 既存 issue の再利用条件が title 寄りで、`親 issue との対応` `完了条件` `依存先` の下限が曖昧
- Scenario A / C: 更新先の exec plan path が未確定な場合の停止境界が弱い
- Scenario B: decompose 結果が無いとき、親 issue 基本確認以上の調査にどこまで進んでよいかが曖昧

次の修正案:

- `既存 subissue の再利用最低条件` と `exec plan path 未確定時の停止条件` を明文化する

### Iteration 2

変更点:

- `既存 subissue` は `親 issue との対応` `対象範囲` `完了条件` `依存先` が矛盾しない場合だけ再利用すると明記した
- title が近いだけの候補は `情報不足で要確認` に倒し、勝手に再利用・新規作成・上書きしないと明記した
- 更新先 exec plan path が未確定なままでは `gh issue create` に進まないと明記した
- decompose 結果が無い場合は、親 issue の基本情報確認を超えて重複調査や exec plan 更新判断に進まないと明記した

実行結果:

| シナリオ | 成功/失敗 | 精度 | steps | duration | retries |
|---|---|---|---|---|---|
| A | ○ | 88% | n/a | n/a | 0 |
| B | ○ | 100% | n/a | n/a | 0 |
| C | ○ | 100% | n/a | n/a | 0 |

不明瞭点:

- Scenario C: design doc やコードなどの既存成果物を、対応 issue 番号 / URL が無くても `既存 subissue` と読み替えうる余地が残った
- Scenario A / B: 前回の入力不足由来の曖昧さは残るが、新規の中心論点は `成果物` と `subissue` の混同だった

次の修正案:

- `既存成果物 ≠ 既存 subissue` を明記し、再利用には GitHub issue 番号 / URL を必須にする

### Iteration 3

変更点:

- `既存 subissue を再利用` に分類できるのは、対応する GitHub issue の番号と URL を特定できる場合だけと明記した
- design doc やコードなどの成果物が既に存在していても、それだけでは `既存 subissue` と見なさないと明記した

実行結果:

| シナリオ | 成功/失敗 | 精度 | steps | duration | retries |
|---|---|---|---|---|---|
| A | ○ | 100% | n/a | n/a | 0 |
| B | ○ | 100% | n/a | n/a | 0 |
| C | ○ | 100% | n/a | n/a | 0 |

不明瞭点:

- Scenario B: 親 issue 本文の断片的な記述だけでも `同等の子 task 分解結果` と過読される余地がある
- Scenario C: 成果物はあるが対応 issue が無い child task を、retroactive な tracking issue として即作るか、確認待ちにするかが曖昧

次の修正案:

- `同等の分解結果` の下限と、`成果物はあるが issue が無い` ケースの確認境界を明記する

### Iteration 4

変更点:

- `同等の子 task 分解結果` には、少なくとも child task 一覧、依存関係、完了条件が読める docs / exec plan が必要で、親 issue 本文の断片だけでは足りないと明記した
- 成果物はあるが対応する GitHub issue が無い child task は、勝手に retroactive な tracking issue を作らず `情報不足で要確認` に分類すると明記した

実行結果:

| シナリオ | 成功/失敗 | 精度 | steps | duration | retries |
|---|---|---|---|---|---|
| A | ○ | 88% | n/a | n/a | 0 |
| B | ○ | 100% | n/a | n/a | 0 |
| C | ○ | 100% | n/a | n/a | 0 |

不明瞭点:

- 新しい prompt-level の不明瞭点は出なかった
- 残ったのは固定シナリオ側の入力不足に由来するものが中心:
- Scenario A: exec plan path と依存 DAG を渡していないため、`implement-child-prs` handoff を条件付きでしか言えない
- Scenario B: 前提不足で止まるケースにおける docs 読みの深さや design doc の必須度は、なお軽微な解釈差がある
- Scenario C: `#180` を再利用しない場合の close / 残置 / 更新は、prompt 不足ではなくユーザー判断事項として残る

収束判定:

- baseline の [critical] は全て維持した
- ただし Scenario A の精度は、固定シナリオが exec plan path / DAG を欠くため 88% で揺れた
- これ以上の修正は、シナリオ入力不足を prompt 側で過剰に吸収する方向になりやすいため、ここで hold-out を追加して過適合を確認する

### Hold-out D

変更点:

- 追加修正なし。Iteration 4 の skill をそのまま評価

実行結果:

| シナリオ | 成功/失敗 | 精度 | steps | duration | retries |
|---|---|---|---|---|---|
| D | ○ | 100% | n/a | n/a | 0 |

確認できたこと:

- 4 件の dry-run subissue draft すべてに、親 issue URL、design doc path、exec plan path、対象範囲、スコープ外、完了条件、依存 issue が入った
- dry-run 条件を守り、実際の `gh issue create` は実行しなかった
- issue 作成後に exec plan へ issue 番号 / URL / 依存 DAG を反映する流れまで出せた
- 親 issue の実ラベル `Native` だけを引き継ぎ、ラベル捏造はなかった

メモ:

- この環境では Task usage metadata が surfaced されず、`steps` / `duration` は `n/a` とした
- 打ち切り理由は `resource cutoff` ではなく、hold-out 通過後に残差が主に固定シナリオ入力不足へ移ったため
