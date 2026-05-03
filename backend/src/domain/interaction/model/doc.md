# interaction/model 現状整理

このディレクトリは、`interaction bounded context` における party / chat / bot / 目的地レコメンド / トピックレコメンドの domain model を置く。
DB テーブル構造をそのまま写すのではなく、domain 上の集約境界と不変条件を優先する。

## 方針

- バリデーション失敗や業務ルール違反は `error` で返す
- error message は日本語ではなく英語ベースに揃える
- `membership` は DB 側の概念として扱い、domain 上では `Party` が `map[UserID]User` を持つ
- `Party` の参加者や状態遷移は interaction context では変更しない
- attachment は現時点では interaction model に含めない
- repository は aggregate root 単位で作り、子 entity を単独 repository として扱わない

## Aggregate Root

### Party

`party.go`

`Party` は party chat の場を表す aggregate root。
interaction context では、party の参加者と chat 操作に関する認可判断の主語になる。

保持しているもの:

- `id PartyID`
- `status PartyStatus`
- `createdAtUnixMs int64`
- `updatedAtUnixMs int64`
- `users map[UserID]User`

保証していること:

- 同じ `UserID` の user を同一 party に二重保持しない
- participant の存在確認を `Party` 経由で行える
- participant でない user は参加者一覧を見られない
- participant でない user は party message を読めない
- participant でない user は party message を送れない
- `SendMessage` で作られる `Message` は必ずこの party に属する

補足:

- 参加者の決定は matchmaking など別 bounded context の責務
- `PartyStatus` の変更は interaction model の責務には置かない
- `Users()` は外部利用のために `UserID` 順の slice にして返す

### PartyDestinationRecommendation

`party_destination_recommendation.go`

`PartyDestinationRecommendation` は party 単位の目的地レコメンド利用状態を表す aggregate root。
`PartyDestinationRecommendationRequest` の集合を所有し、目的地レコメンドに関する party 単位の不変条件を守る。

保持しているもの:

- `partyID PartyID`
- `requests []PartyDestinationRecommendationRequest`
- `requestIndexByID map[DestinationRecommendationRequestID]int`
- `recommendedDestinationIDSet map[DestinationID]struct{}`

保証していること:

- 1 party の目的地レコメンド request は最大 5 回まで
- 1 回の目的地レコメンドで取得する destination は最大 5 件まで
- 直近 request から 1 分未満の追加 request は受け付けない
- 同じ `DestinationRecommendationRequestID` の request を二重保持しない
- `requested` status の request だけが結果確定または失敗確定できる
- ML から目的地が返らなかった場合は `no_destination_found` として正常な終端状態にできる
- `succeeded` status の request だけが destination id を持つ
- `requested / no_destination_found / failed` status の request は destination id を持たない
- 同一 party で過去に推薦済みの destination を再推薦しない
- 同一 response 内で同じ destination を重複記録しない

補足:

- 重複判定キーは internal proto の `Destination.id.value` (`PlaceID.value`) を取り込んだ `DestinationID`
- `IN_PROGRESS` のような transport 都合の status はこの aggregate には持たない

### PartyTopicRecommendation

`party_topic_recommendation.go`

`PartyTopicRecommendation` は party 単位のトピックレコメンド利用状態を表す aggregate root。
`PartyTopicRecommendationRequest` の集合を所有し、トピックレコメンドに関する party 単位の不変条件を守る。

保持しているもの:

- `partyID PartyID`
- `requests []PartyTopicRecommendationRequest`
- `requestIndexByID map[TopicRecommendationRequestID]int`

保証していること:

- 直近 request から 1 分未満の追加 request は受け付けない
- 同じ `TopicRecommendationRequestID` の request を二重保持しない
- `requested` status の request だけが結果確定または失敗確定できる
- `succeeded` status の request は提案 topic 数として必ず 3 を持つ
- `requested / failed` status の request は提案 topic 数を持たない
- 一度提案した topic を再度提案してよい

補足:

- party ごとの総利用回数上限は持たない
- topic 本文や rank は aggregate に保持しない
- bot message として保存された `MESSAGE.content` が、現状で唯一の topic 表示履歴になる

## Entity

### User

`user.go`

`Party` に owned される参加者 entity。
interaction context に必要な表示属性だけ持つ。

保持しているもの:

- `id UserID`
- `name UserName`
- `avatarPath *AvatarPath`

### Message

`message.go`

1 件の party message を表す entity。
message 自体は投稿データを表し、送信可否の認可判断は `Party.SendMessage` が担う。

保持しているもの:

- `id MessageID`
- `partyID PartyID`
- `senderID UserID`
- `content *MessageContent`
- `createdAtUnixMs int64`
- `updatedAtUnixMs int64`

補足:

- `content` は nullable のまま保持できる

### Bot

`bot.go`

bot actor を表す entity。
human participant である `User` とは分離して扱う。

保持しているもの:

- `id BotID`
- `name UserName`

### DestinationRecommendationRequest

`destination_recommendation_request.go`

目的地レコメンド request の履歴 record を表す entity。
現在の usecase / repository で扱う永続化用モデルであり、party 単位の不変条件は `PartyDestinationRecommendation` が担う。

保持しているもの:

- `id DestinationRecommendationRequestID`
- `partyID PartyID`
- `requesterID UserID`
- `requestedAtUnixMs int64`
- `outcome DestinationRecommendationOutcome`

### PartyDestinationRecommendationRequest

`party_destination_recommendation_request.go`

`PartyDestinationRecommendation` に owned される request entity。
1 回の目的地レコメンド request と、その終端 status / destination IDs を表す。

保持しているもの:

- `id DestinationRecommendationRequestID`
- `requesterID UserID`
- `requestedAtUnixMs int64`
- `status DestinationRecommendationRequestStatus`
- `destinationIDs []DestinationID`

保証していること:

- `succeeded` status の request は destination id を 1 件以上持つ
- `requested / no_destination_found / failed` status の request は destination id を持たない
- `DestinationIDs()` は copy を返し、外部から内部 slice を変更できない

補足:

- status 遷移は `PartyDestinationRecommendation` 経由で行う
- 子 entity として扱い、単独 repository は作らない

### PartyTopicRecommendationRequest

`party_topic_recommendation_request.go`

`PartyTopicRecommendation` に owned される request entity。
1 回のトピックレコメンド request と、その終端 status / 提案 topic 数を表す。

保持しているもの:

- `id TopicRecommendationRequestID`
- `requesterID UserID`
- `requestedAtUnixMs int64`
- `status TopicRecommendationRequestStatus`
- `proposedTopicCount int`

保証していること:

- `succeeded` status の request は `proposedTopicCount = 3` を持つ
- `requested / failed` status の request は `proposedTopicCount = 0` を持つ

補足:

- status 遷移は `PartyTopicRecommendation` 経由で行う
- 子 entity として扱い、単独 repository は作らない

## Value Object

### ID

- `PartyID`
- `UserID`
- `BotID`
- `MessageID`
- `DestinationID`
- `DestinationRecommendationRequestID`
- `TopicRecommendationRequestID`

### Party

- `PartyStatus`
  - 許可値: `waiting / active / archive / canceled`

### User

- `UserName`
  - 1 文字以上 50 文字以下
- `AvatarPath`
  - 1 文字以上 2048 文字以下

### Message

- `MessageContent`
  - 1 文字以上 2000 文字以下

### Destination Recommendation

- `Destination`
  - 目的地の stable id、`name`、`latitude`、`longitude`、`url`
- `DestinationRecommendationOutcome`
  - 許可値: `succeeded / no_destination_found / rate_limited / failed`
- `DestinationRecommendationRequestStatus`
  - 許可値: `requested / succeeded / no_destination_found / failed`
- `BotMessageKind`
  - 許可値: `accepted / succeeded_summary / destination_url / no_destination_found / rate_limited / failed`
- `BotMessagePlan`
  - bot 通知種別と destinations の組
- `RecommendationRateLimitPolicy`
  - request interval の判定 policy

### Topic Recommendation

- `GeneratedTopic`
  - topic generator が返した `rank` と `name`
  - `rank` は正の値
  - `name` は 1 文字以上
- `GeneratedTopics`
  - 1 回のトピックレコメンドで使う `GeneratedTopic` の集合
  - 件数は `PartyTopicRecommendationTopicCount`
  - rank は `1..PartyTopicRecommendationTopicCount` が一意に存在する
  - `Topics()` は rank 順の copy を返す
- `TopicRecommendationRequestStatus`
  - 許可値: `requested / succeeded / failed`
- `PartyTopicRecommendationTopicCount`
  - 1 回のトピックレコメンドで提案する topic 数。現在は `3`

## Error

`errors.go`

この model 配下では、失敗を sentinel `error` で返す。

定義済みの error:

- `ErrPartyNotFound`
- `ErrInvalidPartyStatus`
- `ErrUserAlreadyInParty`
- `ErrUserNotInParty`
- `ErrInvalidMessageContent`
- `ErrInvalidUserName`
- `ErrInvalidAvatarPath`
- `ErrInvalidDestinationRecommendationOutcome`
- `ErrInvalidBotMessageKind`
- `ErrInvalidDestinationRecommendationRequestCount`
- `ErrInvalidDestinationRecommendationRequestStatus`
- `ErrInvalidDestinationRecommendationDestinations`
- `ErrDestinationRecommendationRateLimited`
- `ErrDestinationRecommendationRequestLimitExceeded`
- `ErrDestinationRecommendationRequestAlreadyExists`
- `ErrDestinationRecommendationRequestNotFound`
- `ErrDestinationRecommendationRequestAlreadyCompleted`
- `ErrDestinationAlreadyRecommended`
- `ErrInvalidTopicRecommendationRequestStatus`
- `ErrInvalidTopicRecommendationTopicCount`
- `ErrInvalidGeneratedTopic`
- `ErrTopicRecommendationRateLimited`
- `ErrTopicRecommendationRequestAlreadyExists`
- `ErrTopicRecommendationRequestNotFound`
- `ErrTopicRecommendationRequestAlreadyCompleted`

## テスト状況

- `models_test.go`
  - `PartyStatus` の生成
  - `Party` の生成
  - `Message` の生成
  - `Message` が `nil` content を保持できること
  - `MessageContent` の制約
  - `User` の保持値
- `party_destination_recommendation_test.go`
  - `DestinationRecommendationRequestStatus` の生成
  - request status と destination 有無の整合性
  - request interval 制約
  - request count 上限制約
  - request 結果確定
  - `no_destination_found` の正常終端
  - 推薦済み destination の重複防止
- `party_topic_recommendation_test.go`
  - `TopicRecommendationRequestStatus` の生成
  - `GeneratedTopic` の制約
  - `GeneratedTopics` の件数、rank 範囲、rank 重複制約
  - request status と提案 topic 数の整合性
  - request interval 制約
  - request count 上限を持たないこと
  - request 結果確定
  - 3 件以外の topic 数を成功扱いしないこと
  - 重複 topic を許可すること

## 現状の限界 / 未実装

- `Party` に最大参加人数などの制約はまだない
- `PartyDestinationRecommendation` repository は `Destination` を aggregate として扱わず、推薦結果表示用の参照データとして同一 transaction 内で `destinations` table に upsert する
- `PartyTopicRecommendation` repository は未実装
