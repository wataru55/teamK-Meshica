# Buddy Location Validation Backend Design Doc

- Status: Draft
- Target area: `backend`
- Related APIs:
  - `CreateMyInviteCode`
  - `CreateBuddyByInviteCode`
  - `SubscribeMyMatchmakingStatus`
- Related proto:
  - `proto/public/matchmaking/v1/matchmaking.proto`
- Related code:
  - `backend/src/handler/matchmaking.go`
  - `backend/src/usecase/buddy_invite.go`
  - `backend/src/usecase/get_my_buddy.go`
  - `backend/src/infrastructure/community/postgres_user_repository.go`
  - `backend/migrations/20260428120000-add-user-location.sql`

## 1. 目的

バディ招待 API で受け取る緯度経度を backend に保存し、招待する側 userA と招待される側 userB が半径 2km 圏内にいる場合だけバディを作成できるようにする。

また、距離 validation で失敗した場合は、招待する側 userA へ `SubscribeMyMatchmakingStatus` 経由で `BUDDY_STATUS_FAILED` を返し続ける。招待される側 userB は `CreateBuddyByInviteCode` の unary RPC error で失敗を受け取るため、userB には failed status を保存しない。

userA の `BUDDY_STATUS_FAILED` は、userA が該当画面で subscribe connection を張っている間だけ残る状態として扱う。Flutter 側が画面を離れるなどして subscribe connection が切れたら、backend は userA の failed status を `NONE` に戻す。

## 2. 前提

proto は定義済みで、対象 request は緯度経度を持つ。

```proto
rpc CreateMyInviteCode(CreateMyInviteCodeRequest) returns (CreateMyInviteCodeResponse);
rpc CreateBuddyByInviteCode(CreateBuddyByInviteCodeRequest) returns (CreateBuddyByInviteCodeResponse);

message CreateMyInviteCodeRequest {
  double latitude = 1;
  double longitude = 2;
}

message CreateBuddyByInviteCodeRequest {
  string code = 1;
  double latitude = 2;
  double longitude = 3;
}
```

`SubscribeMyMatchmakingStatus` は 5 秒ごとに status を返し続ける。

```proto
enum BuddyStatus {
  BUDDY_STATUS_UNSPECIFIED = 0;
  BUDDY_STATUS_NONE = 1;
  BUDDY_STATUS_FAILED = 2;
  BUDDY_STATUS_SUCCESS = 3;
}
```

DB には既に `users.location` がある。

```sql
CREATE EXTENSION IF NOT EXISTS postgis;

ALTER TABLE users
    ADD COLUMN location GEOGRAPHY(POINT, 4326);
```

## 3. 要件

### 3.1 CreateMyInviteCode

`CreateMyInviteCode` は招待する側 userA が叩く API である。

request の `latitude` / `longitude` は userA の現在地として扱い、認証 user の `users.location` に保存する。

```text
userA calls CreateMyInviteCode(latitude, longitude)
  -> auth user = userA
  -> save userA location
  -> create or reuse invite code
  -> return code
```

### 3.2 CreateBuddyByInviteCode

`CreateBuddyByInviteCode` は招待される側 userB が、userA の invite code を使って叩く API である。

request の `latitude` / `longitude` は userB の現在地として扱い、認証 user の `users.location` に保存する。

その後、code から userA を解決し、userA と userB の距離を検証する。距離が 2km 以上離れている場合は、バディを作成せず、距離が遠すぎる error を返す。

```text
userB calls CreateBuddyByInviteCode(code, latitude, longitude)
  -> auth user = userB
  -> save userB location
  -> resolve code owner = userA
  -> load userA location and userB location
  -> if distance >= 2km, persist failed status for userA only
  -> return distance-too-far error
  -> if distance < 2km, create buddy
```

距離境界は「半径 2km 圏内でないと作れない」なので、`distance < 2000m` または `distance <= 2000m` のどちらを採用するかを実装前に固定する必要がある。本 design doc では安全側に倒し、`ST_DWithin(..., 2000)` を使って「2km 以下なら作成可能」とする。

## 4. 現状

現在の `backend/src/handler/matchmaking.go` は、両 API の緯度経度を受け取っているが捨てている。

```go
_, _ = req.Msg.GetLatitude(), req.Msg.GetLongitude()
```

そのため、現状では userA / userB の location は保存されず、距離 validation も行われない。

また、`SubscribeMyMatchmakingStatus` の `BUDDY_STATUS_FAILED` は現在、`GetMyBuddyUseCase` が error を返した場合だけ使われている。距離 validation 失敗のような「現在失敗中の buddy status」を永続化して返す仕組みはまだない。

## 5. 採用方針

### 5.1 location 保存

両 API とも、request の緯度経度を必ず認証 user の `users.location` に保存する。

- `CreateMyInviteCode`: userA の location を保存する
- `CreateBuddyByInviteCode`: userB の location を保存する

保存対象は request body ではなく、Bearer token から解決した login user とする。

### 5.2 2km validation

`CreateBuddyByInviteCode` で invite code を解決した後、userA と userB の距離を PostGIS で判定する。

```sql
SELECT ST_DWithin(a.location, b.location, 2000)
FROM users AS a
JOIN users AS b ON b.id = $2
WHERE a.id = $1
```

`users.location` は `GEOGRAPHY(POINT, 4326)` なので、距離はメートル単位で扱える。

location が欠けている場合は距離 validation を実行できないため、`FailedPrecondition` 相当の error にする。

### 5.3 BUDDY_STATUS_FAILED は subscribe connection 中だけ残る状態として扱う

`BUDDY_STATUS_FAILED` は、userA の画面が subscribe connection を張っている間は `FAILED` のまま返し続ける状態として扱う。

ただし、永続的に `FAILED` を残すと、userA が後で同じ画面に戻ったときにも古い失敗が表示され続ける。そのため、subscribe connection が切れたタイミングで backend が failed status を clear し、次回以降は `BUDDY_STATUS_NONE` に戻す。

方針:

- 距離 validation 失敗時に userA だけ failed status を保存する
- userB には failed status を保存せず、`CreateBuddyByInviteCode` の unary RPC error だけを返す
- `SubscribeMyMatchmakingStatus` は failed status がある user に対して、各 response で `BUDDY_STATUS_FAILED` を返す
- `SubscribeMyMatchmakingStatus` の connection が切れたら、defer で userA の failed status を clear する
- clear 後の次回 subscribe では、buddy がなければ `BUDDY_STATUS_NONE` を返す

これにより、userA は画面を開いている間は失敗状態を維持でき、Flutter 側は `FAILED` を受けて fail 画面やモーダルを出し続けられる。一方で、画面を離れて subscription が終了した後は backend が `NONE` に戻すため、古い失敗状態が残り続けない。

## 6. DB 方針

### 6.1 users.location

新規 migration は不要。既存の `users.location` を使う。

location 更新 SQL:

```sql
UPDATE users
SET location = ST_SetSRID(ST_MakePoint($3, $2), 4326)::geography
WHERE id = $1
```

PostGIS の point は `(longitude, latitude)` の順で渡す。

### 6.2 buddy status failure table

`BUDDY_STATUS_FAILED` を subscribe connection 中だけ返し続けるため、新規 table を追加する。

候補:

```sql
CREATE TABLE buddy_status_failures (
    user_id UUID NOT NULL,
    status TEXT NOT NULL CHECK (status IN ('failed')),
    related_user_id UUID,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_buddy_status_failures
        PRIMARY KEY (user_id),
    CONSTRAINT fk_buddy_status_failures_user
        FOREIGN KEY (user_id) REFERENCES users(id)
        ON DELETE CASCADE,
    CONSTRAINT fk_buddy_status_failures_related_user
        FOREIGN KEY (related_user_id) REFERENCES users(id)
        ON DELETE SET NULL
);

CREATE INDEX idx_buddy_status_failures_created_at
    ON buddy_status_failures (created_at);
```

`user_id` を primary key にし、同じ user に failed status が複数積み上がらないようにする。距離 validation 失敗が連続した場合は upsert で `related_user_id` / `updated_at` を更新する。

## 7. UseCase 方針

### 7.1 CreateMyInviteCode

既存の `GetMyBuddyInviteCodeUseCase` は名前が古いが、現在の handler では `CreateMyInviteCode` から呼ばれている。

推奨は `CreateMyInviteCodeUseCase` を新設し、location 保存と invite code 発行を 1 usecase にまとめること。

```go
type CreateMyInviteCodeInput struct {
	UserID    buddymodel.UserID
	Latitude  float64
	Longitude float64
}
```

処理順:

1. 緯度経度を validate する
2. 認証 user の `users.location` を更新する
3. 既存の招待コード発行/再利用処理を行う
4. code / expires_at を返す

### 7.2 CreateBuddyByInviteCode

`CreateBuddyByInviteCodeInput` に緯度経度を追加する。

```go
type CreateBuddyByInviteCodeInput struct {
	Code      string
	MyUserID  buddymodel.UserID
	BuddyID   buddymodel.BuddyID
	Latitude  float64
	Longitude float64
}
```

処理順:

1. userB の緯度経度を validate する
2. 認証 userB の `users.location` を更新する
3. code を normalize する
4. invite を取得し、期限切れ・使用済み・自己招待を検証する
5. invite owner userA と userB の距離を検証する
6. 2km 圏外なら userA の failed status を保存し、userB へ距離が遠すぎる error を返す
7. 2km 圏内なら既存 `CreateBuddyUseCase` を呼ぶ
8. invite を consume する

userA の location は `CreateMyInviteCode` 実行時に保存済みである前提。ただし userA location が存在しない場合は failed precondition とする。

### 7.3 SubscribeMyMatchmakingStatus

現在は buddy があるかどうかを `GetMyBuddyUseCase` で確認して `BuddyStatus` を決めている。

修正後は、最初に failed status を確認する。

優先順位:

1. failed status がある: `BUDDY_STATUS_FAILED`
2. buddy が存在する: `BUDDY_STATUS_SUCCESS`
3. buddy が存在しない: `BUDDY_STATUS_NONE`
4. 予期しない error: `BUDDY_STATUS_FAILED` または internal error

`BUDDY_STATUS_FAILED` は送信後も clear しない。connection が続いている間は、次の tick でも `BUDDY_STATUS_FAILED` を返す。

疑似コード:

```go
defer buddyStatusFailureUseCase.Clear(ctx, userID)

failure, err := buddyStatusFailureUseCase.Get(ctx, userID)
if err != nil {
    return internal
}
if failure != nil {
    res.BuddyStatus = BUDDY_STATUS_FAILED
    return stream.Send(res)
}

// failed status がなければ従来通り buddy 有無を見る
```

clear は `SubscribeMyMatchmakingStatus` の connection が終わったタイミングで行う。具体的には handler の stream loop 全体に defer を置き、`ctx.Done()`、client disconnect、send error、handler return のいずれでも clear されるようにする。

注意点として、connection 開始時点で failed status がない user に対しても defer clear を呼んでよい。clear は冪等にし、対象 row がなければ何もしない。

## 8. Error 方針

追加 error:

```go
ErrInvalidUserLocation
ErrBuddyLocationRequired
ErrBuddyLocationTooFar
```

Connect mapping:

| 条件 | Connect code | 備考 |
| --- | --- | --- |
| latitude / longitude が範囲外、NaN、Inf | `InvalidArgument` | request 不正 |
| userA または userB の location がない | `FailedPrecondition` | 位置情報が揃っていない |
| 2km 圏外 | `FailedPrecondition` | 距離が遠すぎる |
| DB 障害 | `Internal` | 既存方針通り |

`CreateBuddyByInviteCode` を叩いた userB には unary RPC の error が返る。userB にも failed status を保存すると、unary error と subscribe response の両方で同じ失敗を受け取り、Flutter 側で二重にモーダルが出る可能性がある。

最小方針:

- userA は `SubscribeMyMatchmakingStatus` の `BUDDY_STATUS_FAILED` で知る
- userB は `CreateBuddyByInviteCode` の unary RPC error で知る
- userB には failed status を保存しない

この方針により、userA には非同期に通知しつつ、userB の二重表示は backend 側で避ける。

## 9. 影響範囲

### 9.1 CreateMyInviteCode

- request の緯度経度を認証 user の `users.location` に保存する
- 招待コード発行/再利用の既存挙動は維持する

### 9.2 CreateBuddyByInviteCode

- request の緯度経度を認証 user の `users.location` に保存する
- invite owner と login user の距離 validation を追加する
- 2km 圏外の場合は buddy を作成しない
- 2km 圏外の場合は userA だけに failed status を保存する
- 2km 圏外の場合、userB には `CreateBuddyByInviteCode` の error を返す

### 9.3 SubscribeMyMatchmakingStatus

`SubscribeMyMatchmakingStatus` は stream 開始直後に 1 回返し、その後 5 秒ごとに返し続ける。修正後は、各 tick で次の順に返却内容を決める。

1. failed status があるかを見る
2. failed status があれば `BUDDY_STATUS_FAILED` を返す
3. failed status は送信後も clear しない
4. failed status がなければ、従来通り buddy 有無を見る
5. buddy があれば `BUDDY_STATUS_SUCCESS` と `buddy` を返す
6. buddy がなければ `BUDDY_STATUS_NONE` を返す

このとき、matchmaking status は従来通り `GetMyMatchmakingStatus` の結果を同じ response に入れる。

返却パターン:

| 状態 | Response | 送信後の副作用 |
| --- | --- | --- |
| failed status あり / buddy なし | `buddy_status = FAILED`, `buddy = nil` | なし。connection 終了まで failed status を維持する |
| failed status あり / buddy あり | `buddy_status = FAILED`, `buddy = nil` | なし。connection 終了まで failed status を維持する |
| failed status なし / buddy なし | `buddy_status = NONE`, `buddy = nil` | なし |
| failed status なし / buddy あり | `buddy_status = SUCCESS`, `buddy = Buddy` | なし |
| connection 終了後 / buddy なし | `buddy_status = NONE`, `buddy = nil` | 前回 connection の defer clear 済み |
| connection 終了後 / buddy あり | `buddy_status = SUCCESS`, `buddy = Buddy` | 前回 connection の defer clear 済み |

failed status は、距離 validation 失敗時には userA にだけ保存される。userB は `CreateBuddyByInviteCode` の unary RPC error を受け取るため、この距離 validation flow では userB の `SubscribeMyMatchmakingStatus` は `BUDDY_STATUS_FAILED` を返さない。

時系列例:

```text
T0 userA subscribes
  -> failed status なし、buddy なし
  -> BUDDY_STATUS_NONE

T1 userB calls CreateBuddyByInviteCode
  -> distance validation failed
  -> save failed status for userA
  -> userB unary RPC returns distance-too-far error

T5 userA subscribe tick
  -> failed status あり
  -> BUDDY_STATUS_FAILED

T10 userA subscribe tick
  -> failed status あり
  -> BUDDY_STATUS_FAILED

T5 userB subscribe tick
  -> failed status なし、buddy なし
  -> BUDDY_STATUS_NONE

T15 userA leaves screen / Flutter cancels subscription
  -> SubscribeMyMatchmakingStatus connection closes
  -> backend clears failed status for userA

T20 userA subscribes again
  -> failed status なし、buddy なし
  -> BUDDY_STATUS_NONE

T10 userB subscribe tick
  -> failed status なし、buddy なし
  -> BUDDY_STATUS_NONE
```

`FAILED` は `SUCCESS` より優先して返す。これは、もし同時期に buddy 作成済み状態と failed status が存在した場合でも、現在の failure を user に見せ続けるためである。ただし通常フローでは、距離 validation 失敗時は buddy を作成しないため、`FAILED` と `SUCCESS` が同時に成立することは想定しない。

failed status の clear は stream.Send 成功後ではなく、connection 終了時に行う。send 成功時に clear すると、userA が画面を開いている間に fail 状態を維持できないためである。

failed status は user 単位で 1 件だけ持つ。距離 validation 失敗が短時間に複数発生した場合は、同じ userA の row を upsert し、最新の `related_user_id` と `updated_at` に更新する。

### 9.4 DB

- `users.location` は既存カラムを使う
- `buddy_status_failures` の新規 migration が必要

### 9.5 mobile

- 両 API に現在地を渡す必要がある
- userA は `SubscribeMyMatchmakingStatus` の `BUDDY_STATUS_FAILED` で距離 validation 失敗を知る
- userA は subscription 中、5 秒ごとに `BUDDY_STATUS_FAILED` を受け取り続ける
- userA が画面を離れるなどして subscription を切ると、backend が failed status を clear する
- userB は `CreateBuddyByInviteCode` の error で距離 validation 失敗を知る
- userB には距離 validation 失敗の failed status を保存しないため、subscribe 由来の二重表示は起きない

## 10. テスト観点

- `CreateMyInviteCode` が認証 user の location を保存してから code を返す
- `CreateBuddyByInviteCode` が認証 user の location を保存する
- invite owner と login user が 2km 圏内なら buddy を作成する
- invite owner と login user が 2km 圏外なら buddy を作成しない
- 2km 圏外なら userA に failed status を保存する
- 2km 圏外なら userB には `CreateBuddyByInviteCode` の error を返し、userB の subscribe はこの理由で `BUDDY_STATUS_FAILED` を返さない
- failed status がある user の `SubscribeMyMatchmakingStatus` は connection 中 `BUDDY_STATUS_FAILED` を返し続ける
- `SubscribeMyMatchmakingStatus` の connection が切れたら failed status を clear する
- clear 後に再 subscribe した場合、buddy がなければ `BUDDY_STATUS_NONE` を返す
- location が missing の場合は failed precondition
- latitude / longitude が不正なら invalid argument
- PostGIS の point 作成時に longitude / latitude の順を間違えない
- 既存の code validation、期限切れ、使用済み、自己招待、waiting 中、既存 buddy ありの error が壊れない

## 11. 今回やらないこと

- proto の追加変更
- mobile 側の位置情報取得 UI
- 位置情報権限の扱い
- 2km の設定値を DB や環境変数で可変にすること
- バディ作成後の位置情報削除
- match worker 側の距離条件
- failed status の理由を backend に保存すること
- failed status の理由を proto に追加して mobile に細かく返すこと
