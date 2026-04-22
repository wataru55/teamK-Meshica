# analytics と観測（骨格）

> ステータス: 骨格のみ。詳細は導入時に別ドキュメント化する。TODO。

## event 命名

- event 命名規約は TBD（snake_case 推奨）

## MVP で最低限計測したい event

- アプリ起動
- ログイン成功 / 失敗
- マッチ参加
- マッチ結果表示（成立 / 未成立）
- チャット開始

## feature doc で明記する項目

feature doc では、必要に応じて次も明記する。

- observable state
- selector
- state 遷移ごとの検証観点

## 採用 SDK

- 実装 package / SDK は未定。決定時にこのセクションを差し替える。
