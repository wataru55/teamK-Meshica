# お店レコメンド（mobile 観点）

Status: Draft

mobile 観点で、チャット画面の「お店の再レコメンド」ボタン押下時の体験と実装境界を定義するドキュメントです。
画面の細かな見た目は Figma と `../reference/DESIGN.md`、チャット画面全体の仕様は `./chat.md` を正とし、本書では目的地レコメンド API を押下アクションとして接続するために必要な状態、契約、責務を定義します。
既存の `ChatRecommendationActions` の見た目を作り直すことはスコープ外です。

## 1. このタスクの目的

- `ChatPage` 下部の `ChatRecommendationActions` にある「お店の再レコメンド」ボタンを、`DestinationRecommendationService.RequestDestinationRecommendation` へ接続する
- 推薦結果を mobile が独自描画せず、backend が作成する bot メッセージを既存のチャットメッセージとして表示する前提を固定する
- stream response の status と、mobile 側の loading / success / failure / empty 相当の扱いを明文化する

## 2. 今回の担当領域

- `mobile`

## 3. 今回編集してよい範囲

- `mobile/` 配下のみ
- `backend/` `ml/` `proto/` は直接編集しない
- 他領域への依存や契約ギャップが見つかった場合は、`mobile/docs/` または `docs/exec-plans/active/` に記録する

## 4. 参照する共通 docs

- `../../AGENTS.md`
- `../../ARCHITECTURE.md`
- `../../../docs/MVP_SCOPE.md`
- `../../../docs/FRONTEND.md`
- `../../../docs/RELIABILITY.md`
- `../rules/architecture.md`
- `../rules/coding.md`
- `../rules/errors.md`
- `../rules/layout.md`
- `../rules/testing.md`
- `../reference/DESIGN.md`
- `../reference/riverpod_action_provider.md`
- `../../../proto/public/interaction/v1/destination-recommendation.proto`
- `./chat.md`
- `../../lib/presentation/pages/chat/ui/page/chat_page.dart`
- `../../lib/presentation/pages/chat/ui/components/chat_recommendation_actions.dart`
- `../../lib/data/service/connect/generated/public/interaction/v1/destination-recommendation.connect.client.dart`
- `../../lib/data/service/connect/generated/public/interaction/v1/destination-recommendation.pb.dart`

## 5. 今回扱う機能範囲

- `ChatPage` の `onRestaurantRecommendationPressed` から目的地レコメンド要求を開始する
- `RequestDestinationRecommendationRequest.party_id` に、route から受け取った `partyId` をそのまま渡す
- `RequestDestinationRecommendationResponse.status` の stream を購読し、terminal status まで action として待機する
- 要求中は「お店の再レコメンド」ボタンの二重押下を防ぐ
- 推薦結果、0 件、制限超過、backend 側の処理失敗は、backend が作成する bot メッセージを既存チャットの message stream / 再取得経由で表示する
- stream 自体の失敗、terminal status 未到達での終了、`UNSPECIFIED` など、bot メッセージを期待できない client 側失敗だけをローカル error として扱う
- 「話題のレコメンド」ボタンは本書のスコープ外とし、目的地レコメンド API へ接続しない

## 6. 画面一覧

- `ChatPage`
  - `chatState` が `data` のときに `ChatBottomArea` と `ChatRecommendationActions` を表示する
  - `onRestaurantRecommendationPressed` で `partyId` を使った目的地レコメンド action を実行する
  - action 実行中は `isRestaurantRecommendationEnabled = false` とし、同一 client からの連打を防ぐ
  - 結果表示は既存の `ChatMessageList` に委ね、推薦結果用のカード、URL preview、ローカルの候補一覧は追加しない
- `ChatRecommendationActions`
  - 既存の `restaurantRecommendationLabel`、`onRestaurantRecommendationPressed`、`isRestaurantRecommendationEnabled` を使って接続する
  - ボタンの見た目、余白、アイコン、文言の大幅変更は行わない

## 7. ユーザージャーニー

1. ユーザーが履歴画面やマッチ結果画面から `ChatPage` を開く
2. `ChatPage` は route の `partyId` を使ってチャット初期表示と message stream 購読を開始する
3. チャット画面の下部に「お店の再レコメンド」ボタンが表示される
4. ユーザーが「お店の再レコメンド」ボタンを押す
5. mobile は `DestinationRecommendationServiceClient.requestDestinationRecommendation(RequestDestinationRecommendationRequest(partyId: partyId))` を開始する
6. backend は party に受付 bot メッセージを投稿する
7. mobile は stream の `IN_PROGRESS` を受け取りながら、ボタンを押下不可にして待機する
8. 推薦処理が完了したら、backend は結果サマリ、URL、0 件、制限超過、失敗のいずれかの bot メッセージを party に投稿する
9. mobile は既存の `SubscribeMyMessageEvents` か、再接続後の `ListPartyMessages` で bot メッセージを受け取り、通常のチャットメッセージとして表示する
10. stream が terminal status に到達したら、mobile は action を完了扱いにしてボタンを再び押せる状態へ戻す
11. stream 自体が失敗した場合、または terminal status なしで終了した場合だけ、リクエスト元 client にローカル error を表示し、ボタンを再び押せる状態へ戻す

## 8. 画面・状態

### `ChatPage`

- `loading`
  - チャット初期表示の loading 中は `ChatBottomArea` 自体をまだ表示しないため、目的地レコメンド要求は開始できない
- `success`
  - 「お店の再レコメンド」ボタンを表示する
  - ボタン押下時に目的地レコメンド action を開始する
  - action 実行中も会話一覧、メッセージ送信、過去メッセージ取得は通常通り維持する
  - action 実行中は「お店の再レコメンド」ボタンだけを無効化する
  - backend が投稿した bot メッセージは、自分 / 他ユーザーの通常メッセージと同じ `ChatMessageList` の入力として扱う
- `empty`
  - 会話履歴が 0 件でも、参加メンバー情報と入力欄が表示できているなら「お店の再レコメンド」ボタンは表示してよい
  - 推薦結果 0 件はチャット画面の empty 状態ではなく、backend の 0 件 bot メッセージとして扱う
- `error`
  - チャット初期取得に失敗している場合は `ChatBottomArea` が表示されないため、目的地レコメンド要求は開始できない
  - 目的地レコメンド action の transport 失敗や契約違反は、チャット画面全体を error に倒さず、一過性アクションの error として扱う
- `requestingDestinationRecommendation`
  - `RequestDestinationRecommendation` stream を開始してから terminal status に到達するまでの一過性状態
  - `IN_PROGRESS` が複数回流れても UI 状態は継続中のままとする
  - ローカルで推薦候補や受付メッセージを optimistic に追加しない
- `destinationRecommendationFailure`
  - stream 接続失敗、stream エラー、terminal status 未到達での終了、`UNSPECIFIED` を受け取った場合に発生する
  - 既存チャット state は維持し、`AlertDialogSheet.error` または `handleAsyncValue` の標準 error 表示でリクエスト元ユーザーだけに知らせる

## 9. bot メッセージ

### 受付メッセージ

ボタン押下直後に、backend は party に受付メッセージを投稿する。

文言例:

- `リクエストを受け付けました。おすすめのランチ先を探しています。`

### 結果サマリメッセージ

推薦結果が返ったら、最初に bot が結果の要約メッセージを 1 件投稿する。

文言例:

- `{num_destination}件の飲食店が見つかりました。`

`num_destination` には実際に返却できた件数を入れる。
ML 側には最大 5 件を要求するが、実際の返却件数は `0..5` 件を取りうる。
mobile は 5 件固定とみなして UI を組まない。

### URL メッセージ

結果サマリメッセージのあとに、実際に返却できた件数ぶんの URL メッセージを bot が投稿する。
各 URL はまとめて 1 メッセージにせず、それぞれ別々のメッセージとして作成される。

例:

- `https://www.google.com/maps/place/...`
- `https://www.google.com/maps/place/...`
- `https://www.google.com/maps/place/...`

mobile は URL を推薦結果モデルへ変換せず、通常の message content として表示する。

### 0 件メッセージ

推薦結果が 0 件だった場合は、URL メッセージを作成せず、bot が 0 件を示すメッセージを投稿する。

文言例:

- `新しいおすすめの目的地は取得できませんでした。`

### 処理失敗メッセージ

受付メッセージの投稿後に推薦処理が失敗した場合、backend は可能であれば party に失敗を示す bot メッセージを追加する。

文言例:

- `おすすめのランチ先を探しましたが、処理に失敗しました。少し時間をおいてもう一度お試しください。`

## 10. backend への依存

- 必要な API
  - `DestinationRecommendationService.RequestDestinationRecommendation(RequestDestinationRecommendationRequest) returns (stream RequestDestinationRecommendationResponse)`
- 生成 client 上の呼び出し
  - `DestinationRecommendationServiceClient.requestDestinationRecommendation(RequestDestinationRecommendationRequest input)`
- 必要な request / response
  - `RequestDestinationRecommendationRequest.party_id`
  - `RequestDestinationRecommendationResponse.status`
  - `RequestDestinationRecommendationStatus.REQUEST_DESTINATION_RECOMMENDATION_STATUS_IN_PROGRESS`
  - `RequestDestinationRecommendationStatus.REQUEST_DESTINATION_RECOMMENDATION_STATUS_SUCCEEDED`
  - `RequestDestinationRecommendationStatus.REQUEST_DESTINATION_RECOMMENDATION_STATUS_FAILED`
  - `RequestDestinationRecommendationStatus.REQUEST_DESTINATION_RECOMMENDATION_STATUS_RATE_LIMITED`
  - `RequestDestinationRecommendationStatus.REQUEST_DESTINATION_RECOMMENDATION_STATUS_NO_DESTINATION_FOUND`
  - `RequestDestinationRecommendationStatus.REQUEST_DESTINATION_RECOMMENDATION_STATUS_UNSPECIFIED`
- mobile 側の扱い
  - route から受け取る `partyId` を、RPC request の `party_id` としてそのまま使う
  - `RequestDestinationRecommendation` は server streaming RPC のため、`connectStreamingTransportProvider` から生成した `DestinationRecommendationServiceClient` で呼び出す
  - `IN_PROGRESS` は推薦処理継続中として扱い、terminal status ではない
  - `SUCCEEDED`、`RATE_LIMITED`、`NO_DESTINATION_FOUND`、`FAILED` は terminal status として action を完了させる
  - terminal status のうち `RATE_LIMITED`、`NO_DESTINATION_FOUND`、`FAILED` は、backend が bot メッセージを投稿する前提のため、mobile のローカル error にはしない
  - `UNSPECIFIED` は契約違反として扱い、Repository で `UnknownDomainException` などの共通例外へ変換する
  - stream が terminal status なしで閉じた場合は、推薦処理の完了を確認できないため client 側失敗として扱う
  - stream の transport error、Connect error、ネットワーク切断は Repository で `AppException` 配下へ変換し、Presentation に生成型や SDK 例外を漏らさない
  - stream が失敗しても、既存の `SubscribeMyMessageEvents` 購読とチャット画面 state は維持する

## 11. 実装方針

- `ChatPage` 直下で generated client を直接呼ばず、`Data -> Domain -> Presentation` の既存レイヤに沿って接続する
- API service は `data/service/destination_recommendation_api_service.dart` と `data/service/destination_recommendation_api_service_connect.dart` のように、生成型を扱う Data 層へ置く
- API service provider は `data/service/providers.dart` に置き、`DestinationRecommendationServiceClient` は streaming transport から作る
- Domain には `DestinationRecommendationRepository` と `RequestDestinationRecommendationUseCase` を追加し、Presentation から Repository を直接呼ばない
- Repository は stream を消費して terminal status を判定し、Presentation に `RequestDestinationRecommendationResponse` や protobuf enum を返さない
- DomainModel を持つ場合は、`succeeded`、`rateLimited`、`noDestinationFound`、`failed` 程度の terminal outcome に正規化する
- `IN_PROGRESS` は Domain の結果として保持せず、action の待機継続だけに使う
- `FAILED` terminal status は backend の失敗 bot メッセージ表示に委ねるため、transport 失敗とは区別する
- stream 購読は画面破棄や action provider 破棄に合わせて cancel し、不要な接続を残さない
- Presentation では `requestDestinationRecommendationActionProvider` のような一過性 Action Provider を追加し、`ref.handleAsyncValue` で loading / error を扱う
- action provider の loading 中だけ `isRestaurantRecommendationEnabled = false` にする
- ボタン押下時は `ref.read(requestDestinationRecommendationActionProvider.notifier).run(partyId: resolvedPartyId)` のように route 由来の `partyId` を渡す
- `ChatPageController` の会話一覧 state には推薦結果を直接追加しない。bot メッセージ反映は既存の `watchMyMessageEvents` と `listPartyMessages` の流れに任せる
- `MockChatRepository` と fake 実装では、必要に応じて受付、結果サマリ、URL の bot 相当メッセージを stream へ流せるようにする。ただし本番実装では mobile が bot メッセージを生成しない

## 12. テスト観点

- 「お店の再レコメンド」ボタン押下で `partyId` を使った目的地レコメンド action が 1 回発火する
- action 実行中は「お店の再レコメンド」ボタンが無効化され、二重押下しても追加リクエストが発火しない
- action 実行中もメッセージ入力欄と送信ボタンの通常操作は維持される
- `RequestDestinationRecommendationRequest.party_id` に route 由来の `partyId` がそのまま入る
- Repository / UseCase が `IN_PROGRESS` を受け取っても完了扱いにせず、terminal status まで待つ
- `SUCCEEDED` を受け取ったら action が完了し、ローカル推薦結果 UI を表示しない
- `RATE_LIMITED` を受け取ったら action が完了し、ローカル error を出さない
- `NO_DESTINATION_FOUND` を受け取ったら action が完了し、チャット画面の empty 状態へ倒さない
- `FAILED` を受け取ったら action が完了し、transport 失敗とは区別する
- `UNSPECIFIED` を受け取った場合は共通例外へ変換され、一過性 error として表示される
- stream が terminal status なしで終了した場合は一過性 error として表示される
- stream の Connect error / transport error は `AppException` 配下へ変換され、生の SDK 例外が Presentation に漏れない
- action の失敗後もチャット画面全体は既存の success state を維持し、再度ボタンを押せる
- backend が投稿した bot メッセージは `SubscribeMyMessageEvents` 経由で通常メッセージとして表示される
- bot メッセージと推薦 action の terminal status が前後しても、mobile はローカルで重複メッセージを追加しない
- `ChatPage` が missing party / missing current user placeholder を表示している場合は目的地レコメンド action を開始できない
- 「話題のレコメンド」ボタン押下では `DestinationRecommendationService` が呼ばれない

## 13. リクエスト制限

- 目的地レコメンドは `party` 全体で 1 分に 1 回までとする
- 制限はユーザー単位ではなく party 単位で判定する
- あるユーザーがリクエストした直後 1 分以内は、同じ party の他ユーザーも再リクエストできない
- mobile は独自の 60 秒 cooldown を持たず、backend の `RATE_LIMITED` status と bot メッセージを正とする
- mobile のボタン無効化は、同一 client の in-flight 中二重押下を防ぐための UI 状態であり、party 全体の rate limit 判定ではない

## 14. 今回やらないこと

- 「話題のレコメンド」ボタンの backend 連携
- mobile 側でのレコメンド結果カード、地図、URL preview の独自実装
- mobile 側での bot メッセージ生成
- mobile 側の独自 cooldown timer
- backend / ml / proto の変更
- analytics event の実装

## 15. 未確定事項

- bot メッセージの最終文言
- URL だけでなく店名も同一メッセージに含めるか
- `FAILED` terminal status を受け取ったが失敗 bot メッセージが stream / 再取得で届かない場合に、mobile が追加のローカル error を出すべきか

## 16. 実装メモ

- `destination-recommendation.connect.client.dart` と `destination-recommendation.connect.spec.dart` は、proto ファイル名の `-` が import prefix に混ざると Dart 構文エラーになる。現時点の mobile 生成物では prefix を `_` に補正して `DestinationRecommendationServiceClient` を利用する。
- `proto` を再生成した場合は、上記 2 ファイルの import prefix が Dart の識別子として有効かを確認する。

## 17. エージェントに渡す指示の骨子

```text
前提:
- お店レコメンドの mobile 仕様は mobile/docs/design-doc/place-recommend.md を正とする
- チャット画面全体の仕様は mobile/docs/design-doc/chat.md を正とする
- 見た目の詳細は Figma と mobile/docs/reference/DESIGN.md を参照する
- 編集可能なのは mobile/ 配下のみ
- backend / ml / proto は別担当

やってほしいこと:
1. DestinationRecommendationService の generated client を Data 層の ApiService で包む
2. Domain に Repository / UseCase を追加し、stream status を mobile 用 terminal outcome へ正規化する
3. ChatPage の「お店の再レコメンド」ボタンを一過性 Action Provider へ接続する
4. action 実行中の二重押下防止と transport 失敗時の error 表示を実装する
5. 推薦結果は mobile で独自表示せず、backend bot メッセージを既存チャットメッセージとして表示する
6. 他領域への依存や契約ギャップがあれば prompt ではなく docs に残す
```
