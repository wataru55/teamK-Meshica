# interaction/model 現状整理

このディレクトリは、`interaction bounded context` におけるチャット関連の domain model を置く場所として作られている。
現時点では、`Party` と `Message` を中心に、必要な ID / Value Object / error を定義している。

## 方針

- DB テーブル構造をそのまま model に写すのではなく、domain 上の概念を優先している
- `membership` は DB 側の概念として扱い、domain 上では `Party` が `map[UserID]User` を持つ
- `Party` の参加者や状態遷移は interaction context では変更しない
- バリデーション失敗や業務ルール違反は `error` で返す
- error message は日本語ではなく英語ベースに揃える
- 共通の `string_length.go` は持たず、各 Value Object が自分で入力制約を判定する
- attachment は現時点では interaction model に含めない

## 主要モデル

### 1. Party

`party.go`

`Party` はチャットの場を表す aggregate root。

保持しているもの:

- `id PartyID`
- `status PartyStatus`
- `createdAtUnixMs int64`
- `updatedAtUnixMs int64`
- `users map[UserID]User`

主な振る舞い:

- `NewParty`
- `Users`

現在の業務ルール:

- 同じ `UserID` のユーザーは `NewParty` で二重に渡せない
- participant の重複確認は `map` により O(1) で行う

補足:

- `Party` は interaction context では読み取り中心のモデルとして扱う
- 参加者の決定は matchmaking など別 bounded context の責務
- `PartyStatus` の変更も interaction model の責務には置かない
- `Users()` は外部利用のために `UserID` 順の slice にして返す

### 2. User

`user.go`

`Party` の参加者として保持する entity。現時点では interaction context に必要な最小属性だけ持つ。

保持しているもの:

- `id UserID`
- `name UserName`
- `avatarPath *AvatarPath`

補足:

- `name` と `avatar_path` は表示に必要なので interaction 側にも持たせている
- `avatarPath` は nullable を表現するため `*AvatarPath`

### 3. Message

`message.go`

`Message` は 1 件の投稿を表す aggregate root。

保持しているもの:

- `id MessageID`
- `partyID PartyID`
- `senderID UserID`
- `content *MessageContent`
- `createdAtUnixMs int64`
- `updatedAtUnixMs int64`

主な振る舞い:

- `NewMessage`

現在の業務ルール:

- `content` は nullable のまま保持できる

注意:

- `senderID` が `party` の参加者かどうかは `Message` 単体や `Party` では判定しない
- 投稿時の sender membership 確認は `interaction/service/party_user_membership_service.go` で `PartyRepository.HasUser` を経由して行う

## Value Object / ID

### ID

- `PartyID`
- `UserID`
- `MessageID`

### Party 系

- `PartyStatus`
  - 許可値: `waiting / active / archive / canceled`

### User 系

- `UserName`
  - 1 文字以上 50 文字以下
- `AvatarPath`
  - 1 文字以上 2048 文字以下

### Message 系

- `MessageContent`
  - 1 文字以上 2000 文字以下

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

## テスト状況

`models_test.go` で以下を確認している。

- `PartyStatus` の生成
- `Party` の生成
- `Message` の生成
- `Message` が `nil` content を保持できること
- `MessageContent` の制約
- `User` の保持値

`service/party_user_membership_service_test.go` で以下を確認している。

- sender が party participant のときだけ membership check が通ること
- party lookup が失敗した場合の失敗
- sender が party participant でない場合の失敗

## 現状の限界 / 未実装

- `Party` に最大参加人数などの制約はまだない
- repository 実装や usecase との接続はまだ未着手
