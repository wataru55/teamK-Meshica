# チャット画面（mobile 観点）

mobile 観点でチャット画面を定義するドキュメントです。
画面の細かな見た目は Figma と `../reference/DESIGN.md` を正とし、本書では画面状態、導線、実装境界、backend 依存を定義します。
共通テンプレートは `../reference/feature_template.md` を参照してください。

## 1. このタスクの目的

- マッチ成立後のグループチャット体験を定義し、`ChatPage` の表示状態とデータ取得フローを明文化する
- `InteractionService` を前提に、会話履歴取得、参加者取得、購読開始、メッセージ送信の mobile 実装方針を揃える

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
- `../../lib/pages/chat_page.dart`
- `../../lib/data/service/connect/generated/public/interaction/v1/interaction.pb.dart`
- `../../lib/data/service/connect/generated/public/interaction/v1/interaction.connect.client.dart`
- `../../lib/data/service/connect/generated/public/interaction/v1/interaction.connect.spec.dart`

## 5. 今回扱う機能範囲

- `ChatPage` 表示時の `ListPartyMessages` 実行
- `ChatPage` 表示時の `ListPartyParticipants` 実行
- session scope の共有 `SubscribeMyMessageEvents` 購読から受信した message event の画面反映
- マッチング画面からチャット画面へ遷移する導線
- 会話履歴の loading / success / empty / error 状態
- 参加メンバー情報の表示
- 自分 / 他ユーザー / bot の送信メッセージ描画
- OGP 情報付き Google Maps URL メッセージの描画
- 送信ボタン押下時の `SendPartyMessage` 実行
- stream で受信した新規メッセージの画面反映
- `before_message_id` を使った過去メッセージの追加取得

## 6. 画面一覧

- `ChatPage`
  - route から受け取る `partyId` を、チャット対象の `party_id` として扱う
  - 画面 Appear 時に `listPartyMessages`、`listPartyParticipants` を発火し、共有 message events provider を監視する
  - `ListPartyMessagesResponse.messages` を会話一覧として表示する
  - `ListPartyParticipantsResponse.users` を参加メンバー情報として表示する
  - `Message.is_bot` が `true` の場合は bot メッセージとして扱い、通常参加者とは別の固定プロフィールアイコンを表示する
  - `Message.is_bot` が `false` の場合は `Message.sender_id` とログイン中ユーザー ID の比較で、自分が送信したメッセージかどうかを判定する
  - `Message.ogp_image_url` と `Message.ogp_image_description` の有無に応じて、通常 URL / 店名リンク / OGP カードの吹き出しを出し分ける
  - 送信ボタン押下時に `sendPartyMessage` を発火する
- `MatchmakingPage`
  - グループチャットへボタン押下時に、対象 `party_id` を `partyId` としてチャット画面へ遷移する
  - チャット初期化は `ChatPage` 側で行い、遷移自体は購読開始でブロックしない

## 7. ユーザージャーニー

1. ユーザーが履歴画面やマッチ結果画面からチャット画面を開く
2. マッチング画面から遷移する場合は、グループチャットへボタン押下時に `party_id` を route 引数としてチャット画面へ渡す
3. `ChatPage` の Appear を契機に、対象 `party_id` に対して `InteractionServiceClient.listPartyMessages(...)` と `InteractionServiceClient.listPartyParticipants(...)` を開始し、session scope の共有 message events provider を監視する
4. 初回データ取得中はチャット画面の loading 状態を表示する
5. 取得成功時は参加メンバーのプロフィールアイコンと会話履歴を表示する
6. bot メッセージは `Message.is_bot` をもとに固定プロフィール「mechicaちゃん」として表示し、通常参加者のプロフィール画面へは遷移させない
7. OGP 情報付きメッセージは `Message.ogp_image_url` と `Message.ogp_image_description` の有無に応じて吹き出し表示を切り替える
8. `subscribeMyMessageEvents` で新規 `PartyMessageEvent.message` を受信したら、現在表示中の `partyId` に一致するものだけ会話一覧へ反映する
9. ユーザーがメッセージを入力して送信ボタンを押す
10. `SendPartyMessageRequest(party_id, content)` を使って `sendPartyMessage` を実行する
11. 送信成功時は入力欄を空にし、チャット継続状態へ戻る
12. ユーザーがさらに過去のメッセージを見たい場合は、会話一覧を上方向へスクロールし、一覧先頭到達を契機に追加取得する
13. 追加取得時は `ListPartyMessagesRequest.before_message_id` に現在最古の `message.id` を入れて過去メッセージを取得し、成功時は一覧先頭へ追記する
14. 初回取得失敗時は error、会話履歴 0 件なら empty を表示し、再試行できるようにする

## 8. 画面・状態

### `ChatPage`

- `loading`
  - 初回表示で会話履歴と参加メンバー情報を取得中であることが分かる状態を表示する
  - 会話一覧や参加メンバー一覧はまだ描画しない
  - `subscribeMyMessageEvents` 自体は session scope の共有 provider が保持し、ChatPage はその event を監視する
- `success`
  - backend から返る `ListPartyMessagesResponse.messages` は最新メッセージ順だが、mobile では時系列順に並べ替えて描画する
  - 各メッセージは `Message.is_bot` を優先して bot / 非 bot を判定し、非 bot の場合は `Message.sender_id` によって自分送信 / 他ユーザー送信を描き分ける
  - 参加メンバー一覧は `ListPartyParticipantsResponse.users` をそのまま表示対象にする
  - 参加メンバーのプロフィールアイコンは `User.avatar_url` を契約上の参照先として扱う
  - ただし MVP では `avatar_url` の実データは返らない前提とし、`listPartyParticipants` を発火したうえで stub avatar を表示する
  - bot メッセージは `ListPartyParticipantsResponse.users` に含まれるユーザーではなく、固定表示名 `mechicaちゃん` と `mobile/assets/images/bot.png` を使って描画する
  - `subscribeMyMessageEvents` で受信した `PartyMessageEvent.message` は、現在表示中の `partyId` に一致する場合だけ既存一覧の末尾へ追記する
  - 一覧先頭までスクロールした場合は、現在最古の `message.id` を `before_message_id` に入れて過去メッセージを追加取得する
  - 追加取得したメッセージは既存一覧の先頭へ追記する
  - stream 切断時も既存の会話履歴と参加メンバー表示は維持し、チャット画面全体は `success` のまま扱う
- `empty`
  - `messages` が 0 件のときは、まだ会話が始まっていないことが分かる empty 表示を出す
  - empty 専用の文言は表示しない
  - 参加メンバー情報と入力欄は表示したままにする
  - 送信操作は可能とする
- `error`
  - `listPartyMessages` または `listPartyParticipants` の初回取得に失敗した場合は、チャット本文の代わりに error 表示を出す
  - 再試行 CTA から `listPartyMessages`、`listPartyParticipants` を再実行できるようにする。message event 購読は共有 provider の再接続に委ねる
- `sending`
  - `sendPartyMessage` 実行中は送信ボタンの二重押下を防ぐ
  - 入力中テキストは保持する
- `sendFailure`
  - 送信失敗時は入力中テキストを保持したまま再送できるようにする
  - 初回取得済みの会話履歴と参加メンバー表示は維持する

## 9. UI 仕様

- 見た目のトーン、余白、タイポグラフィは `../reference/DESIGN.md` に揃える
- 画面上部には `ListPartyParticipantsResponse.users` をもとにした参加メンバーのプロフィールアイコン列を表示する
- プロフィールアイコンは将来 `User.avatar_url` を用いる前提とする
- MVP では `avatar_url` の実データが返らないため、参加メンバーアイコンは stub 表示とする
- 会話本文はスクロール可能な一覧で表示する
- 過去メッセージの追加取得は、一覧先頭への到達をトリガーに行う無限スクロールで実装する
- 自分のメッセージは右寄せ、他ユーザーのメッセージは左寄せで表示する
- bot メッセージは左寄せで表示し、通常参加者ではなく固定プロフィールとして扱う
- bot メッセージのプロフィールアイコンは `mobile/assets/images/bot.png` を使う
- bot メッセージのプロフィールアイコンをタップしてもプロフィール画面へ遷移しない
- bot メッセージのプロフィールアイコン横の名前は `mechicaちゃん` と表示する
- `Message.is_bot` が `true` の吹き出しは背景色に `accent` を使い、吹き出し内の文字色は白にする
- `Message.is_bot` が `true` の場合は、自分メッセージ判定より bot 表示を優先する
- メッセージ本文は選択可能にし、OS 標準の選択メニューからコピーできるようにする
- メッセージ本文に `http://`、`https://`、`www.` で始まる URL が含まれる場合は、該当範囲をハイライトし、タップで外部ブラウザまたは対応アプリを開く
- OGP 表示に使う `Message.ogp_image_url` と `Message.ogp_image_description` は、null ではなく、trim 後に空文字でない場合に「存在する」と扱う
- `Message.ogp_image_url` と `Message.ogp_image_description` がどちらも存在する場合は、吹き出し内に上から画像、説明文の順で表示する OGP カードとして描画する
- OGP カードの説明文は `Message.ogp_image_description` を表示し、`Message.content` は Google Maps URL としてカードの遷移先に使う
- `Message.ogp_image_description` だけが存在する場合は、`Message.ogp_image_description` を店名として表示し、`Message.content` の Google Maps URL を遷移先にしたリンク風テキストの吹き出しとして描画する
- `Message.ogp_image_url` が存在しても `Message.ogp_image_description` が存在しない場合は、カードに必要な表示名が不足しているため通常 URL 吹き出しへ fallback する
- `Message.ogp_image_url` と `Message.ogp_image_description` がどちらも存在しない場合は、現在通り `Message.content` の Google Maps URL を吹き出しで表示する
- 自分メッセージ判定は `Message.sender_id` とログイン中ユーザー ID の比較で行う
- ログイン中ユーザー ID は mobile 側の認証情報 Provider から取得する
- 画面下部にはメッセージ入力欄と送信ボタンを固定表示する
- 送信ボタン押下時は入力欄の文字列を `SendPartyMessageRequest.content` として扱う
- ヘッダーの部屋名は、当面 route から受け取る `partyId` をそのまま表示する
- stream 再接続中は、画面上部に接続状態が分かるインライン表示を出す

## 10. backend への依存

- 必要な API
  - `InteractionService.SendPartyMessage(SendPartyMessageRequest)`
  - `InteractionService.ListPartyMessages(ListPartyMessagesRequest)`
  - `InteractionService.ListPartyParticipants(ListPartyParticipantsRequest)`
  - `InteractionService.SubscribeMyMessageEvents(SubscribeMyMessageEventsRequest)`
- 生成 client 上の呼び出し
  - `InteractionServiceClient.sendPartyMessage(SendPartyMessageRequest input)`
  - `InteractionServiceClient.listPartyMessages(ListPartyMessagesRequest input)`
  - `InteractionServiceClient.listPartyParticipants(ListPartyParticipantsRequest input)`
  - `InteractionServiceClient.subscribeMyMessageEvents(SubscribeMyMessageEventsRequest input)`
- 必要な request / response
  - `SendPartyMessageRequest.party_id`
  - `SendPartyMessageRequest.content`
  - `SendPartyMessageResponse.message`
  - `ListPartyMessagesRequest.party_id`
  - `ListPartyMessagesRequest.limit`
  - `ListPartyMessagesRequest.before_message_id`
  - `ListPartyMessagesResponse.messages`
  - `Message.id`
  - `Message.party_id`
  - `Message.sender_id`
  - `Message.is_bot`
  - `Message.content`
  - `Message.ogp_image_url`
  - `Message.ogp_image_description`
  - `Message.created_at_unix_ms`
  - `Message.updated_at_unix_ms`
  - `ListPartyParticipantsRequest.party_id`
  - `ListPartyParticipantsResponse.users`
  - `User.id`
  - `User.name`
  - `User.avatar_url`
  - `SubscribeMyMessageEventsRequest`（request body なし）
  - `PartyMessageEvent.message`
- mobile 側の扱い
  - route から受け取る `partyId` は RPC request の `party_id` としてそのまま使う
  - マッチング画面からの遷移時は、route へ渡す `partyId` をチャット画面側で `party_id` として扱う
  - `listPartyMessages`、`listPartyParticipants` の初期化は `ChatPage` 表示後に開始する
  - `subscribeMyMessageEvents` は `presentation/shared/message_events/` の session scope provider が 1 本だけ購読し、開始可否は画面遷移をブロックしない
  - 初回 `ListPartyMessagesRequest.limit` は `50` とする
  - 初回 `ListPartyMessagesRequest.before_message_id` は未指定とする
  - 過去メッセージの追加取得時も `ListPartyMessagesRequest.limit` は `50` とする
  - 追加取得時は現在最古の `Message.id` を `ListPartyMessagesRequest.before_message_id` に設定する
  - `ListPartyMessagesResponse.messages` は backend から最新メッセージ順で返る前提とする
  - mobile 側では受け取った `ListPartyMessagesResponse.messages` を時系列順に正規化して会話履歴の描画元にする
  - bot メッセージ判定は `Message.is_bot` を使い、`is_bot = true` の場合は `ListPartyParticipantsResponse.users` に送信者が含まれない可能性がある前提で固定 bot 表示にする
  - 自分送信メッセージ判定は `Message.sender_id` を使う。ただし `Message.is_bot = true` の場合は bot 表示を優先する
  - `Message.content` は通常メッセージ本文であり、OGP 表示時は Google Maps URL の遷移先として扱う
  - `Message.ogp_image_url` は OGP カードの画像 URL として扱う
  - `Message.ogp_image_description` は OGP カード説明文、または画像がない場合の店名リンク表示として扱う
  - `listPartyParticipants` は MVP でも発火する
  - `User.avatar_url` は将来の実データ受け取り用の契約として扱う
  - MVP では `avatar_url` の実データは返らない前提のため、プロフィールアイコン表示は stub avatar を使う
  - `subscribeMyMessageEvents` は `party_id` を受け取らないため、stream で受信した `PartyMessageEvent.message` は mobile 側で現在表示中の `partyId` に絞り込んで会話一覧の描画対象に含める

## 11. 実装方針

- 初回表示時の unary fetch は `ChatPageController`、message event stream の購読開始と再接続は shared provider へ責務を寄せる
- `ChatPage` は route から受け取った `partyId` を Controller に渡して初期化を依頼し、描画とユーザー操作の中継に専念する
- `Controller` は chat 画面の唯一の state 更新窓口とし、初回表示、再試行、追加取得、送信、stream 受信のすべてをここ経由で反映する
- 初期表示は `loadChat` のような 1 つの UseCase で扱い、UseCase が会話履歴取得と参加者情報取得を並列実行する
  - 会話履歴の取得
  - 参加者情報の取得
- `Controller` は `loadChat` の成功を待ちつつ、共有 message events provider の接続状態と最新 event を監視する。`subscribeMyMessageEvents` の開始そのものは画面遷移や初回描画完了の条件にしない
- Repository は Connect / Protobuf の生成型を DomainModel へ変換し、Presentation には API 契約モデルを直接持ち込まない
- Repository は unary RPC と stream の I/O 詳細を吸収し、Controller / UseCase からは `partyId` を受け取って chat 用の model / event を返す境界に寄せる
- 会話メッセージ表示用モデルには少なくとも次の情報を持たせる
  - `messageId`
  - `partyId`
  - `senderId`
  - `isBot`
  - `content`
  - `ogpImageUrl`
  - `ogpImageDescription`
  - `sentAt`
  - `lastUpdatedAt`
  - `isMine`
- 会話メッセージ表示用モデルまたは UI 変換層では、通常 URL / 店名リンク / OGP カードを判定できる表示種別を持たせる
- `isBot` が `true` の場合は `isMine` より優先して bot 表示にし、送信者表示名と avatar は固定値へ正規化する
- `ogpImageUrl` と `ogpImageDescription` は optional な契約として扱い、空文字は null 相当へ正規化する
- 画面 state は「会話履歴」「参加メンバー」「送信中状態」「追加取得中状態」「購読状態」を別々の一時変数として散らさず、1 つの `ChatPageState` に集約して描画判断できる形を優先する
- 参加メンバー情報は `user.id` を key に引ける形へ変換し、`sender_id` から送信者情報を参照できるようにする
- 自分メッセージ判定に使うログイン中ユーザー ID は認証情報 Provider から取得し、View が直接 session storage や route 引数を参照しない形を優先する
- 初回描画に必要な会話履歴と参加者情報は UseCase で束ね、UI state では 1 つのチャット画面状態として統合して扱う
- 初期化完了判定は「会話履歴と参加者情報の取得結果がそろった時点」で行い、stream の購読開始可否とは切り分ける
- `ListPartyMessages` のレスポンス順は backend の最新メッセージ順を前提とし、Repository / UseCase で UI 表示用の時系列順へ正規化する
- `Message.created_at_unix_ms` は mobile domain では `sentAt`、`Message.updated_at_unix_ms` は `lastUpdatedAt` として正規化する
- 過去メッセージの追加取得は、一覧先頭到達を契機に 1 回ずつ発火させ、追加取得中の重複リクエストを防ぐ
- 追加取得時は現在保持している一覧から最古メッセージを特定し、その `messageId` を `before_message_id` に変換して Repository へ渡す
- stream で受信した新着メッセージは既存一覧の末尾へ反映し、追加取得で取得した過去メッセージは既存一覧の先頭へ反映する
- `sendPartyMessage` 成功レスポンスの `message` は会話一覧へ即時反映する
- 共有 message events provider で受信した `message` は、現在表示中の `partyId` に一致するものだけ `messageId` を使って既存一覧と重複排除したうえで反映する
- `sendPartyMessage` の成功レスポンスと `subscribeMyMessageEvents` の受信イベントが同一 `messageId` を持つ場合、会話一覧には 1 件だけ保持する
- stream 切断時も既存 state は破棄せず、自動再接続を試みる
- 再接続成功後は必要に応じて最新メッセージを再取得し、stream 切断中の取りこぼしを補完する
- 初回取得失敗時の retry は `listPartyMessages`、`listPartyParticipants` を個別に UI から叩き直すのではなく、`loadChat` を含む `Controller` の初期化処理を再実行する形に寄せる。message event 購読の復旧は shared provider の責務とする
- `sendPartyMessage` 成功後に入力欄を clear する
- 過去メッセージの追加取得は、現在最古の `message.id` を `before_message_id` に渡して実行する
- 追加取得結果は既存メッセージ一覧の先頭へマージする

## 12. テスト観点

- `ChatPage` 表示時に `listPartyMessages`、`listPartyParticipants` がそれぞれ 1 回だけ呼ばれ、共有 message events provider が監視される
- マッチング画面のグループチャットへボタン押下時に `party_id` を使ったチャット遷移が発火する
- マッチング画面のグループチャットへボタン押下時点では `listPartyMessages`、`listPartyParticipants`、`subscribeMyMessageEvents` が発火しない
- `listPartyMessages` と `listPartyParticipants` は同じ `party_id` を使い、`subscribeMyMessageEvents` は共有 provider から request body なしで 1 本だけ呼ばれる
- 初回 `listPartyMessages` が `limit = 50` で呼ばれる
- 初回 `listPartyMessages` は `before_message_id` 未指定で呼ばれる
- `loading` 中は会話履歴の代わりにローディング表示が出る
- `success` 時に `ListPartyMessagesResponse.messages` を時系列順へ正規化した本文が描画される
- `Message.sender_id` に応じて自分メッセージと他ユーザーメッセージの UI が切り替わる
- `Message.is_bot = true` の場合は `sender_id` とログイン中ユーザー ID が一致しても bot メッセージとして表示される
- bot メッセージの吹き出し背景が `accent`、文字色が白になる
- bot メッセージのプロフィールアイコンに `mobile/assets/images/bot.png` が使われる
- bot メッセージのプロフィールアイコンをタップしてもプロフィール画面へ遷移しない
- bot メッセージのプロフィールアイコン横に `mechicaちゃん` と表示される
- メッセージ本文が選択可能で、OS 標準の選択メニューからコピーできる
- メッセージ本文内の URL がハイライトされ、タップで外部ブラウザまたは対応アプリを開く
- `ogp_image_url` と `ogp_image_description` がどちらも存在するメッセージは、画像上・説明文下の OGP カード吹き出しとして表示される
- OGP カードをタップすると `content` の Google Maps URL を外部ブラウザまたは対応アプリで開く
- `ogp_image_description` だけが存在するメッセージは、店名を表示したリンク風テキストの吹き出しとして表示され、タップで `content` の Google Maps URL を開く
- `ogp_image_url` と `ogp_image_description` がどちらも存在しないメッセージは、現在通り `content` の Google Maps URL が吹き出しに表示される
- `ogp_image_url` だけが存在するメッセージは通常 URL 吹き出しへ fallback する
- `listPartyParticipants` が発火し、MVP では参加メンバーアイコンに stub avatar が使われる
- 共有 message events provider で受信した `PartyMessageEvent.message` のうち、現在表示中の `partyId` に一致するものが会話一覧へ反映される
- `sendPartyMessage` 成功レスポンスの `message` が会話一覧へ即時反映される
- `sendPartyMessage` の成功レスポンスと `subscribeMyMessageEvents` の受信イベントが同一 `messageId` を持つ場合でも、会話一覧には 1 件だけ表示される
- stream 切断時も既存の会話履歴表示が維持される
- stream 再接続中に画面上部のインライン表示が出る
- 再接続成功後に必要な最新メッセージ再取得が発火する
- 一覧先頭までスクロールしたときに `before_message_id` 付きの `listPartyMessages` が発火する
- 追加取得したメッセージが一覧の先頭へ追記される
- 追加取得中に一覧先頭へ再到達しても、重複して `listPartyMessages` が発火しない
- 送信ボタン押下で `sendPartyMessage` が発火する
- 送信中は二重送信できない
- 送信失敗時も入力中のテキストが保持される
- `messages` が 0 件なら empty 表示になる
- empty 時に専用文言が表示されない
- 初回取得失敗時に error 表示と再試行導線が出る

## 13. 今回やらないこと

- 添付ファイル送信
- ユーザーが任意画像を送信する機能（OGP 画像の受信表示は本書の対象）
- 既読状態や未読件数の管理
- メッセージ編集 / 削除
- リアクション
- 入力中インジケーター
- お店 / 話題の再レコメンド導線の backend 連携

## 14. 未確定事項

- 現時点ではなし

## 15. エージェントに渡す指示の骨子

```text
前提:
- チャット画面の mobile 仕様は mobile/docs/design-doc/chat.md を正とする
- 見た目の詳細は Figma と mobile/docs/reference/DESIGN.md を参照する
- 編集可能なのは mobile/ 配下のみ
- backend / ml は別担当

やってほしいこと:
1. ChatPage の仕様を本ドキュメントに合わせる
2. ListPartyMessages / ListPartyParticipants と共有 message events provider を使って初期表示とリアルタイム更新を実装する
3. Message.is_bot、Message.sender_id、参加者情報を使って bot / 自分 / 他ユーザーの会話表示を組み立てる
4. Message.ogp_image_url / Message.ogp_image_description / Message.content を使って通常 URL / 店名リンク / OGP カードの吹き出しを出し分ける
5. 送信ボタンから SendPartyMessage を配線する
6. backend 依存や未確定事項を prompt ではなく docs に残す
```
