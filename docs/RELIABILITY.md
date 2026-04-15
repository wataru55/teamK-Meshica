# RELIABILITY.md

信頼性要件は、AI が検証できる具体さで書く必要があります。

## 指針

- 性能目標は測定可能な閾値にする
- 起動、停止、復旧の期待値を定義する
- 可能な限り、ログ、メトリクス、トレースで検証できる形にする

## MVP で意識する対象

- ログイン失敗が無言で落ちないこと
- マッチ作成処理が失敗した場合に再試行や失敗状態が判別できること
- チャットルーム生成や初回メッセージ送信が失敗しても原因を追えること

## 例

- service startup completes under a fixed threshold
- key user journeys stay under latency budgets
- no critical background job fails silently
