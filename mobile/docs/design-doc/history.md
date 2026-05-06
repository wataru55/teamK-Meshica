# 履歴画面（mobile 観点）

mobile 観点で履歴画面を定義するドキュメントです。
画面の細かな見た目は Figma と `../reference/DESIGN.md` を正とし、本書では画面状態、導線、実装境界、backend 依存を定義します。
共通テンプレートは `../reference/feature_template.md` を参照してください。

## 1. このタスクの目的

- ユーザーが過去に参加したグループチャットへ迷わず再訪できる履歴導線を定義する
- `InteractionService.ListParties` を前提に、`HistoryPage` の表示状態と描画に必要な契約を明文化する

## 2. 今回の担当領域

- `mobile`

## 3. 今回編集してよい範囲

- `mobile/` 配下のみ
- 他領域への依存は `mobile/docs/` または `docs/exec-plans/active/` に記録し、`backend/` `ml/` は直接編集しない

## 4. 参照する共通 docs

- `../../AGENTS.md`
- `../../ARCHITECTURE.md`
- `../../../docs/MVP_SCOPE.md`
- `../../../docs/FRONTEND.md`
- `../../../docs/RELIABILITY.md`
- `../reference/DESIGN.md`
- `../../../proto/public/interaction/v1/interaction.proto`
- `../../lib/presentation/pages/history/ui/history_page.dart`
- `../../lib/data/service/connect/generated/public/interaction/v1/interaction.pb.dart`
- `../../lib/data/service/connect/generated/public/interaction/v1/interaction.connect.client.dart`
- `../../lib/data/service/connect/generated/public/interaction/v1/interaction.connect.spec.dart`

## 5. 今回扱う機能範囲

- `HistoryPage` 表示時の `ListParties` 実行
- 履歴一覧の loading / success / empty / error 状態
- `success` / `empty` 状態での pull-to-refresh 再取得
- 履歴セルでの結成日、最新メッセージ本文の描画
- 履歴セル押下によるチャット画面への遷移

## 6. 画面一覧

- `HistoryPage`
  - 画面 Appear 時に `listParties` を発火する
  - session scope の共有 message events provider を監視し、最新メッセージを履歴セルへ反映する
  - 取得した履歴一覧を一覧表示する
  - セル押下で `party.id` を使ってチャット画面へ遷移する

## 7. ユーザージャーニー

1. ユーザーが履歴画面を開く
2. `HistoryPage` の Appear を契機に `InteractionServiceClient.listParties(ListPartiesRequest())` を 1 回実行する
3. レスポンス待機中は履歴一覧の loading 状態を表示する
4. 取得成功時は各 `PartySummary` を履歴セルとして表示する
5. ユーザーが任意のセルを押す
6. `party.id` を使って対象チャット画面へ遷移する
7. データが 0 件なら empty、取得失敗なら error を表示し、再試行できるようにする
8. `success` / `empty` 状態では、一覧領域を下方向へ引くと `ListParties` を再実行できる
9. 共有 message events provider が `PartyMessageEvent.message` を受信したら、`message.party_id` が既存履歴に一致するセルの last message を更新し、そのセルを先頭へ移動する
10. 未知の `party_id` の event、または message event stream の再接続成功時は、`ListParties` を再実行して backend 契約由来の一覧へ同期する

## 8. 画面・状態

### `HistoryPage`

- `loading`
  - 画面表示直後に `ListParties` 実行中であることが分かる状態を表示する
  - `HistoryPage` の一覧領域内中央にローディングインジケーターを表示する
  - ローディング中も画面全体のレイアウトは維持し、入力ブロック用の overlay は使わない
  - 履歴セルはまだ描画しない
- `success`
  - `Repository` が返す履歴一覧 DomainModel を一覧として描画する
  - `ListPartiesResponse.parties` は、各 `party_id` に紐づく最後のメッセージが新しい順で backend から返る前提とする
  - 各セルには次の情報を表示する
    - カレンダーアイコン用の結成日: `PartySummary.party.created_at_unix_ms`
    - チャット遷移用 ID: `PartySummary.party.id`
    - ラストメッセージ本文: `PartySummary.last_message.content`
  - `last_message` が存在しない party では、ラストメッセージ本文の代わりに `チャットを開始しましょう！` を表示する
  - 最新メッセージ送信日時は、`last_message` の有無にかかわらず履歴セルには表示しない
  - 日付バッジの月 / 日表示の整形は mobile 側で行う
  - 結成日が端末ローカル時刻の当日なら、日付バッジの月ラベル部分は `今日` と表示し、バッジの強調色を `accent` に切り替える
  - 一覧を下方向へ引くと `ListParties` を再実行できる
  - 共有 message events provider から既存 party の新着 message を受け取った場合、`lastMessage.content` と `lastMessage.sentAt` を更新し、対象セルを先頭へ移動する
  - 未知 party の新着 message、または message event stream の再接続成功時は `ListParties` を再実行する
- `empty`
  - `parties` が 0 件のときは、履歴がまだないことが分かる empty 表示を出す
  - empty 時は、履歴が空であることが分かる簡単な UI を表示する
  - empty 専用 CTA は置かない
  - エラー表示とは分ける
  - empty 表示中も下方向へ引くことで `ListParties` を再実行できる
- `error`
  - 通信失敗や想定外レスポンス時はエラーダイアログを表示する
  - ダイアログには `ListParties` を再実行する再試行ボタンを表示する
  - エラー発生時も履歴画面のレイアウト自体は維持する
  - error UI はモーダルではなく、`HistoryPage` の一覧領域内中央に `AlertDialogSheet.error` を表示する

## 9. UI 仕様

- 見た目のトーン、余白、タイポグラフィは `../reference/DESIGN.md` に揃える
- 履歴セルは現行 `history_cell.dart` の構造を踏襲し、次の要素を最低限表示する
  - 月 / 日のカレンダーバッジ
  - 最新メッセージ本文
  - 右端の遷移シェブロン
- セル全体をタップ領域とし、`GroupChatRoute(groupId: party.id)` でチャット画面へ遷移する
- ラストメッセージ本文は 1 行で省略表示する
- `last_message` が存在しない場合、本文欄には `チャットを開始しましょう！` を表示する
- `created_at_unix_ms` は Unix milliseconds として受け取り、端末ローカル時刻でカレンダーバッジ用の月 / 日へ整形する
- `created_at_unix_ms` が端末ローカル時刻の当日なら、カレンダーバッジの月ラベル部分に `今日` を表示し、バッジの色を `accent` にする
- `updated_at_unix_ms` は DomainModel の `lastMessage.sentAt` として保持するが、履歴セルの表示には使わない
- 画面上部のフィルターチップは見た目だけ残し、MVP では表示切り替え機能を持たせない
- empty 時は、履歴が空であることが分かる簡単な文言のみを表示する
- empty 専用 CTA は表示しない
- error 時は、エラーダイアログと再試行ボタンを表示する
- `success` / `empty` 状態では、一覧領域に pull-to-refresh を提供する

## 10. backend への依存

- 必要な API
  - `InteractionService.ListParties(ListPartiesRequest)`
  - `InteractionService.SubscribeMyMessageEvents(SubscribeMyMessageEventsRequest)`（session scope の共有 provider が 1 本だけ購読）
- 生成 client 上の呼び出し
  - `InteractionServiceClient.listParties(ListPartiesRequest input)`
- 必要な request / response
  - `ListPartiesRequest`
  - `ListPartiesResponse.parties`
  - `ListPartiesResponse.PartySummary.party.id`
  - `ListPartiesResponse.PartySummary.party.created_at_unix_ms`
  - `ListPartiesResponse.PartySummary.last_message.content`
  - `ListPartiesResponse.PartySummary.last_message.updated_at_unix_ms`
  - `PartyMessageEvent.message.party_id`
  - `PartyMessageEvent.message.content`
  - `PartyMessageEvent.message.updated_at_unix_ms`
- mobile 側の扱い
  - 初期表示時の request は追加パラメータなしの `ListPartiesRequest()` とする
  - MVP では `ListPartiesRequest` に `limit` 指定がない前提で、履歴一覧は全件取得する
  - `ListPartiesResponse.parties` は、各 `party_id` に紐づく最後のメッセージが新しい順で backend から返る前提とする
  - 一覧の並び順は backend の返却順をそのまま採用する
  - generated protobuf 型から DomainModel への変換は `data` 層で担当する
  - カレンダーバッジ表示に必要な文字列整形は `presentation` 層で担当する
  - `last_message` が未設定の party も表示対象に含め、本文欄には `チャットを開始しましょう！` を表示する
  - `last_message.updated_at_unix_ms` は DomainModel に保持するが、履歴セルには表示しない
  - 新着 message event の `party_id` が既存履歴に一致する場合は、`Message.content` と `Message.updated_at_unix_ms` を `HistorySummary.lastMessage` へ反映する
  - 新着 message event の `party_id` が既存履歴に存在しない場合、mobile 側で履歴セルを合成せず `ListParties` を再取得する

## 11. 実装方針

- 現在の static な `_historyItems` は API レスポンス由来の DomainModel / PageState へ置き換える
- `HistoryPage` は Appear 時に 1 度だけ `listParties` を呼ぶライフサイクルを持つ
- Appear 後は `success` / `empty` 状態で pull-to-refresh による再取得を許可する
- generated protobuf 型は `data` 層に閉じ込め、Presentation から直接参照しない
- proto 契約から DomainModel へ変換する責務は Repository / Mapper 層へ寄せる
- message event stream の購読と再接続は `presentation/shared/message_events/` の shared provider が担当し、`HistoryPageController` は provider state を listen して表示中の履歴一覧へ反映する
- TODO: 履歴一覧の取得は、`limit` を追加するだけでは解決しない。最後のメッセージが新しい順でソートされた後に新規メッセージが来ると順序がずれるため、ページング方式と並び順整合の扱いを backend / mobile で再設計する
- TODO: 上記を整理するまでは、MVP として履歴一覧は全件 fetch を採用する
- DomainModel `HistorySummary` は少なくとも次の情報を持つ
  - `partyId`
  - `partyCreatedAt`
  - `lastMessage?.content`
  - `lastMessage?.sentAt`
- presentation 用の PageState / 表示モデルは少なくとも次の情報を持つ
  - `partyId`
  - `monthLabel`
  - `dayLabel`
  - `lastMessageContent`
  - `isToday`
- チャット遷移は UI で文字列を組み立て直さず、`party.id` をそのまま route 引数に渡す

## 12. テスト観点

- `HistoryPage` 表示時に `listParties` が 1 回だけ呼ばれる
- `loading` 中は履歴セルではなくローディング表示が出る
- `success` 時に `created_at_unix_ms` 由来の日付バッジが描画される
- `success` 時に `created_at_unix_ms` が当日なら日付バッジに `今日` が描画され、強調色が `accent` になる
- `success` 時に `last_message.content` 由来の本文が描画される
- `ListPartiesResponse.parties` が最後のメッセージが新しい順で描画される
- `last_message` が存在する party でも最新メッセージ送信日時は表示されない
- `last_message` が存在しない party では `チャットを開始しましょう！` が表示される
- セル押下で `party.id` を用いたチャット遷移が発火する
- `parties` が空なら empty 表示になる
- empty 時に履歴が空であることが分かる簡単な UI が表示される
- API 失敗時にエラーダイアログと再試行ボタンが表示される
- 再試行ボタン押下で `ListParties` が再実行される
- `success` / `empty` 状態で pull-to-refresh により `ListParties` が再実行される
- 既存 party の message event で対象セルの最新メッセージが更新され、先頭へ移動する
- 未知 party の message event で `ListParties` が再実行される
- message event stream の再接続成功時に `ListParties` が再実行される

## 13. 今回やらないこと

- 履歴一覧のページネーション
- 未読件数表示
- 参加者一覧や参加者アバターの表示
- party 個別購読 API を使った履歴一覧のリアルタイム更新
- フィルターチップの backend 連携

## 14. 未確定事項

- 現時点ではなし

## 15. エージェントに渡す指示の骨子

```text
前提:
- 履歴画面の mobile 仕様は mobile/docs/design-doc/history.md を正とする
- 見た目の詳細は Figma と mobile/docs/reference/DESIGN.md を参照する
- 編集可能なのは mobile/ 配下のみ
- backend / ml は別担当

やってほしいこと:
1. HistoryPage の仕様を本ドキュメントに合わせる
2. ListParties を使って履歴一覧を取得し、loading / success / empty / error を実装する
3. party.id を使ったチャット遷移を配線する
4. backend 依存や未確定事項を prompt ではなく docs に残す
```
