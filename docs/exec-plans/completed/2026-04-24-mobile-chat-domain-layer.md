# 実行計画: mobile チャット domain layer

## 目的

`docs/design-doc/chat.md` を前提に、チャット画面の次 PR で data / presentation を接続できるよう、先に domain 層の契約と use case を揃える。

## 対象範囲

- `mobile/lib/domain/model/` にチャット用 DomainModel を追加する
- `mobile/lib/domain/repository_interface/` にチャット Repository 契約を追加する
- `mobile/lib/domain/usecase/` にチャット用 UseCase を追加する
- `mobile/test/domain/usecase/` に対応テストを追加する
- `mobile/docs/design-doc/chat.md` の購読 API 前提を generated proto に合わせて更新する

## スコープ外

- `mobile/lib/data/**` の API service / Repository 実装
- `mobile/lib/presentation/**` の controller / state / UI 接続
- `backend/` `ml/` の変更

## 前提

- unary 取得は `party_id` 単位で行う
- stream 購読は `SubscribeMyMessageEvents()` を前提とし、`partyId` での絞り込みは次 PR の controller 側で行う
- `currentUserId` は次 PR で `currentUserIdProvider` から controller が取得して domain use case に渡す
- 既存 UI / routing の `groupId` 命名は今回変更しない

## 実施ステップ

1. chat design doc と generated proto の差分を確認し、購読 API の前提を docs へ反映する
2. `ChatMessage` `ChatParticipant` `ChatLoadResult` の DomainModel を追加する
3. `ChatRepository` 契約と provider を追加する
4. `LoadChatUseCase` `ListPartyMessagesUseCase` `SendPartyMessageUseCase` `WatchMyMessageEventsUseCase` を追加する
5. use case の unit test を追加し、format / codegen / analyze / test を通す

## 検証観点

- `LoadChatUseCase` が `partyId` / `currentUserId` / `limit=50` を使って messages と participants を束ねること
- `ListPartyMessagesUseCase` が初回取得と追加取得の両方で request 引数を正しく伝播すること
- `SendPartyMessageUseCase` と `WatchMyMessageEventsUseCase` が repository 契約を薄くラップしていること
- chat design doc が `SubscribeMyMessageEvents()` 前提へ更新されていること

## 進捗メモ

- この段階では domain 層のみを追加し、data / presentation への接続は次 PR で行う
- `.opencode/memories/code_review_rule.md` は checkout 上に存在しなかったため、mobile 配下の既存ルールを正として実装する
