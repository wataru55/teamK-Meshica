# 実行計画: mobile マッチメイキング data layer

## 目的

`MatchmakingPage` の UI 結線前段として、既存の `MatchmakingSessionRepository` を実 API / mock の両方で解決できる data 層を追加する。

## 対象範囲

- `mobile/lib/data/service/` に matchmaking session / party participants 用 API service を追加する
- `mobile/lib/data/repository_impl/` に `MatchmakingSessionRepositoryImpl` と mapper を追加する
- `mobile/lib/di/` に prod / mock override を追加する
- `mobile/test/` に repository / fake repository / DI のテストを追加または更新する

## スコープ外

- `MatchmakingPage` の controller / state / UI 結線
- `HomePage` 向け `SubscribeMyMatchmakingStatus` の domain / data 追加
- avatar preload、画面遷移、chat 側 repository の追加
- 例外種別ごとに `MatchmakingPage` の復帰導線を出し分ける UI 仕様整理

## 前提

- 仕様は `mobile/docs/design-doc/matchmaking-mvp.md` を正とする
- 後続 PR の UI 接続先は `mobile/lib/presentation/pages/matchmaking/ui/matchmaking_page.dart` とし、`mobile/lib/pages/matchmaking_page.dart` は触らない
- `ListPartyParticipants` は matchmaking 専用に閉じず、chat でも再利用できる shared service として切り出す
- 例外方針は既存 repository に合わせ、ApiService 例外は素通し、ローカル契約不整合のみ `StateError` に倒す
- 現状の `MatchmakingPage` は例外種別を問わず error state に倒し、`ErrorStateView` 経由でホームへ戻す運用とする
- `NetworkException` など待機継続を前提に再接続・再同期できる失敗を reconnect 導線へ寄せる分岐は後続タスクで扱う

## 実施ステップ

1. `MatchmakingSessionApiService` と `PartyParticipantsApiService` を追加する
2. `MatchmakingSessionRepositoryImpl` と mapper を実装する
3. prod / mock override と `MockMatchmakingSessionRepository` を追加する
4. repository / mock / DI テストを追加する
5. format、analyze、対象 test を実行する

## 検証観点

- `startMatchmaking` が `partyId` 未設定イベントを無視し、設定済みイベントだけを返すこと
- `getMatchedParty` が backend の返却順と `avatarPath` の nullable を保って変換すること
- `users == 0`、blank `partyId`、participant 必須値欠落が `StateError` になること
- mock override で `matchmakingSessionRepositoryProvider` が解決できること
