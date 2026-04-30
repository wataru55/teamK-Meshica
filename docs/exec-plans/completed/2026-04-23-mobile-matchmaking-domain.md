# 実行計画: mobile マッチメイキング domain

## 目的

`MatchmakingPage` の UI 実装へロジックを接続する前段として、page-flow 専用の domain 契約を追加する。今回のブランチでは `MatchedParty` の DomainModel、`MatchmakingSessionRepository`、関連 use case と provider を揃え、後続の data / presentation 実装が乗る土台を作る。

## 対象範囲

- `mobile/lib/domain/model/` に `MatchedParty` / `MatchedPartyParticipant` を追加する
- `mobile/lib/domain/repository_interface/` に `MatchmakingSessionRepository` を追加する
- `mobile/lib/domain/usecase/` に `start` / `cancel` / `get matched party` の use case を追加する
- `mobile/lib/domain/repository_interface/providers.dart` と `mobile/lib/domain/usecase/providers.dart` に provider を追記する
- 変更内容に対応する domain test を `mobile/test/domain/` に追加する

## スコープ外

- `MatchmakingPage` の UI state 結線
- `MatchmakingService` / `InteractionService` を使う data 層実装
- `HomePage` の `SubscribeMyMatchmakingStatus` 系 repository / use case
- avatar preload、自分を中央へ寄せる並び替え
- backend / proto の変更

## 前提

- 仕様は `mobile/docs/design-doc/matchmaking-mvp.md` を正とする
- 実装対象の UI は `mobile/lib/presentation/pages/matchmaking/ui/matchmaking_page.dart` を正とし、未参照の `mobile/lib/pages/matchmaking_page.dart` は触らない
- `StartMatchmaking` の domain 返り値は `Stream<String>` に正規化し、emit 値は `partyId` のみとする
- `ListPartyParticipantsResponse.users` が 0 件だった場合の contract error 化は、後続の data 層実装で担保する
- `subscribeMyMatchmakingStatus` 系の domain 契約はホーム画面側の別タスクとして維持する

## 実施ステップ

1. `matchmaking-mvp.md` と既存 `profile` 実装を確認し、page-flow 専用の domain 契約を確定する
2. `MatchedParty` / `MatchedPartyParticipant` を `freezed` で実装する
3. `MatchmakingSessionRepository` と 3 つの use case、provider を追加する
4. domain test を追加し、use case が repository 呼び出しをそのまま仲介することを確認する
5. `build_runner`、`analyze`、対象 test を実行して後続タスクへ渡せる状態にする

## 検証観点

- `MatchedParty` が `partyId` と backend 返却順の `participants` を保持できること
- `MatchedPartyParticipant.avatarPath` を nullable で表現できること
- `StartMatchmakingUseCase` が repository の `Stream<String>` をそのまま返すこと
- `CancelMatchmakingUseCase` が repository を 1 回だけ呼び、例外を握り潰さないこと
- `GetMatchedPartyUseCase` が `partyId` をそのまま repository に渡すこと

## 進捗メモ

- 着手時点では `mobile/lib/domain/model/` に matchmaking page 専用の model が未作成
- `MatchmakingPage` の UI は `lib/presentation/pages/matchmaking/ui/` 配下に実装済みだが、state / domain / data の結線は未着手
- ホーム画面向けの `MatchmakingStatus` / `UserActivityStatus` / `OverallMatchingStatus` は先行して存在するが、本ブランチでは変更しない
