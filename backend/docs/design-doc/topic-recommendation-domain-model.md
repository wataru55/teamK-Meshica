# トピックレコメンド backend domain model 仕様

- Status: Draft
- Target area: `backend`
- Related business spec: `../../../wiki/トピックレコメンド仕様書.md`
- Related proto: `../../../proto/internal/topic_generator/v1/topic_generator.proto`

## 1. 目的

この文書は、トピックレコメンド機能を backend の DDD 観点で設計するための仕様をまとめる。

business spec は、ユーザー体験と bot 投稿の流れを正とする。この文書では、その仕様を `interaction bounded context` の aggregate / entity / value object / usecase / repository に落とし込み、どの集約がどの不変条件を守るかを明示する。

## 2. 前提

- トピックレコメンドは party の会話を促すために bot が話題を提案する機能である。
- トピックレコメンドは party 単位で利用制限を持つ。
- 各 party は、直近の受理済みトピックレコメンド request から 1 分経つまで次の request を受理できない。
- party ごとの総利用回数上限は設けない。
- 一度提案した topic を再度提案してよい。
- topic 専用の保存テーブルは作らない。
- bot 投稿は既存の message table に保存する。
- 現状、過去に提案した topic 一覧は取得できない。
- 1 回のトピックレコメンドで party に提案する topic は 3 件である。
- `GenerateTopicResponse.topics` が 3 件未満の場合は成功ではなく失敗として扱う。

## 3. 境界

### backend の責務

- requester が対象 party の参加者であることを確認する。
- party 単位の 1 分 rate limit を守る。
- topic generator の response を検証する。
- topic が 3 件返った場合だけ成功として扱う。
- topic generator の error または topic が 3 件未満の response を失敗として扱う。
- bot の受付 message / 成功 message / 失敗 message を party message として保存する。
- topic の本文は topic 専用テーブルに保存しない。

### topic generator の責務

- `party_id` を受け取り、会話のきっかけになる topic 候補を返す。
- backend が求める 3 件の topic を返す。生成できない場合は error を返す。
- topic の rank と name を返す。

`GenerateTopicResponse.topics` が 3 件である制約は proto では表現できないため、backend が検証する。
ただし、topic generator との契約上は 3 件を返すか error であり、backend は 4 件以上から 3 件を選別する分岐を持たない。

```proto
message GenerateTopicRequest {
  string party_id = 1;
}

message GenerateTopicResponse {
  repeated Topic topics = 1;
}

message Topic {
  int32 rank = 1;
  string name = 2;
}
```

## 4. Aggregate Root

### Party

既存の `Party` aggregate は party chat の場を表す。

保証すること:

- requester が party participant であることを確認できる。
- participant でない user は party message を読めない。
- participant でない user は party message を送れない。
- `Party.SendMessage` で作られる `Message` は必ずその party に属する。

トピックレコメンドでの役割:

- request 権限の確認に使う。
- bot 投稿を party message として作るときに使う。

持たせないもの:

- 直近のトピックレコメンド request 時刻。
- トピックレコメンド request の履歴。
- 生成された topic の履歴。

理由:

- `Party` は chat と participant 認可の主語であり、recommendation 利用状態まで持たせると aggregate が大きくなる。
- トピックレコメンド固有の rate limit は、別 aggregate で閉じて守れる。

### PartyTopicRecommendation

`PartyTopicRecommendation` は party 単位のトピックレコメンド利用状態を表す aggregate root とする。

保持するもの:

- `partyID PartyID`
- `requests []PartyTopicRecommendationRequest`
- `requestIndexByID map[TopicRecommendationRequestID]int`

保証すること:

- 同じ `TopicRecommendationRequestID` の request を二重保持しない。
- 直近の受理済み request から 1 分未満の追加 request は受理しない。
- party ごとの request 数上限は持たない。
- `requested` status の request だけが `succeeded` または `failed` に遷移できる。
- terminal status の request は再度変更できない。
- 成功として確定できるのは、topic generator が指定件数である 3 件の topic を返した場合だけである。
- topic generator が 3 件未満の topic を返した場合は `failed` として確定する。
- `succeeded` request は提案 topic 数として必ず 3 を持つ。
- 過去に生成済みの topic と同じ topic を再生成してもよい。

この aggregate が守らないこと:

- requester が party participant かどうか。
- bot message の保存可否。
- topic 本文の永続化。
- topic の重複禁止。

補足:

- rate limit の基準は「受理済み request」であり、rate limit により拒否された試行は次回の 1 分判定を延長しない。
- request を受理した時点で `requested` request を作る。topic generator 呼び出し前に request を予約することで、同時 request に対しても rate limit を守りやすくする。
- 永続化実装では、`FindByPartyID` / `Save` の transaction または row lock により、同一 party の同時 request が 2 件受理されないようにする。

## 5. Entity

### PartyTopicRecommendationRequest

`PartyTopicRecommendation` に owned される request entity。

保持するもの:

- `id TopicRecommendationRequestID`
- `requesterID UserID`
- `requestedAtUnixMs int64`
- `status TopicRecommendationRequestStatus`
- `proposedTopicCount int`

保証すること:

- `requested` status の request は `proposedTopicCount = 0` である。
- `succeeded` status の request は `proposedTopicCount = 3` である。
- `failed` status の request は `proposedTopicCount = 0` である。
- status 遷移は `PartyTopicRecommendation` 経由でのみ行う。

status:

| status | 意味 |
| --- | --- |
| `requested` | request を受理し、topic generator の結果待ち |
| `succeeded` | 提案する topic 3 件が決まり、成功 message を投稿する状態 |
| `failed` | generator error、3 件未満の topic response、保存失敗などで失敗した状態 |

`rate_limited` は request entity の status にはしない。rate limited は request を受理していないため、aggregate の request 履歴には入れず、usecase が error / event / bot message として扱う。

## 6. Value Object

### TopicRecommendationRequestID

1 回のトピックレコメンド request を識別する ID。

### TopicRecommendationRequestStatus

`requested / succeeded / failed` のみを許可する。

### GeneratedTopic

topic generator が返した topic を backend domain で扱うための value object。

保持するもの:

- `rank int32`
- `name string`

保証すること:

- `name` は空文字にしない。
- `rank` は正の値にする。

補足:

- `GeneratedTopic` は aggregate root ではない。
- topic 専用テーブルを作らないため、`GeneratedTopic` 自体は永続化対象ではない。
- bot 投稿文を作るための一時的な domain value として扱う。

### GeneratedTopics

1 回のトピックレコメンドで party に提案する topic 集合を表す value object。

保持するもの:

- `topics []GeneratedTopic`

保証すること:

- topic 数は `PartyTopicRecommendationTopicCount = 3` である。
- rank は `1..3` が一意に存在する。
- rank が重複している topic 集合は生成できない。
- rank が範囲外の topic 集合は生成できない。
- `Topics()` は rank 順の copy を返す。

補足:

- topic の本文重複は許可する。
- `PartyTopicRecommendation.RecordRecommendationResult` は `GeneratedTopics` を受け取り、rank の整合性が取れた topic 集合だけを成功として記録する。

## 7. Repository

### PartyTopicRecommendationRepository

repository interface は domain 層の repository package に置く。

実装は infrastructure 層で行う。

想定 interface:

```go
type PartyTopicRecommendationRepository interface {
    FindByPartyID(ctx context.Context, partyID interactionmodel.PartyID) (*interactionmodel.PartyTopicRecommendation, error)
    Save(ctx context.Context, recommendation *interactionmodel.PartyTopicRecommendation) error
}
```

永続化するもの:

- topic recommendation request の ID。
- party ID。
- requester ID。
- requested at。
- status。
- proposed topic count。

永続化しないもの:

- generated topic の本文。
- generated topic の rank。
- generated topic 専用の履歴。

DB 側で必要な制約:

- request ID の一意性。
- party ID / requested at で直近 request を取得できる index。

DB 側で保証しないもの:

- topic の重複禁止。
- topic 本文の履歴取得。

## 8. Usecase

### RequestTopicRecommendationUseCase

usecase は複数 aggregate と外部 adapter を協調させる application service とする。

処理フロー:

1. login user を requester として解決する。
2. `PartyRepository` から `Party` を取得する。
3. `Party` で requester が party message を読める、または送れる participant であることを確認する。
4. `PartyTopicRecommendationRepository` から `PartyTopicRecommendation` を取得する。存在しなければ空の aggregate を作る。
5. `PartyTopicRecommendation.ReserveRequest` を呼び、1 分 rate limit を確認しながら request を予約する。
6. rate limited の場合は request を保存せず、拒否 response / bot message / event を返す。
7. request 予約を保存する。
8. bot が「トピックレコメンドを受け付けました。トピックを考えています。」を party に投稿する。
9. topic generator に `GenerateTopic(party_id)` を送る。
10. generator error または `topics` が 3 件未満の場合、`RecordFailure` を呼び、失敗 message を投稿する。
11. `topics` が 3 件返った場合、`RecordSuccess(requestID, 3)` を呼び、成功 message を投稿する。
12. aggregate の request status と bot message を保存する。

成功時の bot message 例:

```text
こんな話題はどうですか？

1. 最近ハマっているランチのお店
2. 週末に行ってみたい場所
3. 最近知って便利だったツール
```

失敗時の bot message:

```text
トピックの取得に失敗しました。時間を置いてお試しください。
```

### transaction 方針

rate limit を守るため、request 予約は generator 呼び出し前に保存する。

推奨する永続化順:

1. transaction で `PartyTopicRecommendation` を lock して request を `requested` として保存する。
2. transaction 外で topic generator を呼ぶ。
3. transaction で request を `succeeded` または `failed` に更新し、対応する bot message を保存する。

理由:

- generator 呼び出し中に DB transaction を長時間保持しない。
- 同時 request は request 予約の時点で rate limit により弾ける。
- generator が失敗しても request は履歴として残り、直後の連続 request を防げる。

注意:

- 受付 message をどの transaction で保存するかは実装時に決める。
- 受付 message 保存に失敗した場合に request を失敗扱いにするか、request 予約自体を rollback するかは実装方針として明示する必要がある。
- 成功 / 失敗 message 保存と request terminal status 更新は、ユーザーに見える結果と domain 状態のずれを避けるため同一 transaction に寄せる。

## 9. Domain Event

business spec の出来事は、backend domain 上では次の conceptual event として扱う。

| event | 発生タイミング |
| --- | --- |
| `TopicRecommendationRequested` | user が request を送った |
| `TopicRecommendationAccepted` | request が rate limit を通過し、受理された |
| `TopicRecommendationRejected` | rate limit、party 不存在、参加者でないなどで受理されなかった |
| `TopicRecommendationGenerated` | party に提案する topic 3 件が決定した |
| `TopicRecommendationFailed` | generator error、3 件未満の topic response、保存失敗などで失敗した |
| `TopicRecommendationDelivered` | bot の成功 message が party に保存された |

実装上、これらを domain event 型として永続化するか、log / bot message / status 更新として表現するかは別判断とする。

ただし、`TopicRecommendationAccepted` 以降はユーザーに bot message が見えるため、request status と message 保存の整合性を重視する。

## 10. Failure Mode

| 条件 | backend の扱い |
| --- | --- |
| party が存在しない | request を受理しない |
| requester が party participant でない | request を受理しない |
| 直近の受理済み request から 1 分未満 | rate limited として request を受理しない |
| topic generator が error を返す | request を `failed` にし、失敗 message を投稿する |
| `GenerateTopicResponse.topics` が 3 件未満 | request を `failed` にし、失敗 message を投稿する |
| topic name が空文字 | generator response 不正として request を `failed` にする |
| 成功 message の保存に失敗 | request と message の整合性を保つため transaction を rollback し、失敗扱いを検討する |
| 失敗 message の保存に失敗 | request は `failed` にし、log / retry 方針を検討する |

## 11. 非対象

- mobile の画面実装。
- topic generator の推薦ロジック。
- topic 専用テーブルの追加。
- 過去 topic 一覧取得 API。
- 過去 topic との重複排除。
- party ごとの総利用回数制限。

## 12. 実装時の命名案

domain model:

- `backend/src/domain/interaction/model/party_topic_recommendation.go`
- `backend/src/domain/interaction/model/party_topic_recommendation_request.go`
- `backend/src/domain/interaction/model/topic_recommendation_request_id.go`
- `backend/src/domain/interaction/model/topic_recommendation_request_status.go`
- `backend/src/domain/interaction/model/generated_topic.go`

domain repository:

- `backend/src/domain/interaction/repository/party_topic_recommendation_repository.go`

infrastructure:

- `backend/src/infrastructure/interaction/postgres_party_topic_recommendation_repository.go`

usecase:

- `backend/src/usecase/request_topic_recommendation.go`

adapter:

- `backend/src/infrastructure/ml/topic_generator.go`

## 13. 未決事項

- 受付 message 保存失敗時に request 予約を rollback するか、failed として残すか。
- 失敗 message 保存失敗時の retry / compensating action。
- `TopicRecommendationAccepted` などの event を明示的な domain event として実装するか。
