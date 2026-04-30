# 実行計画: mobile buddy API design doc

関連 design doc: `mobile/docs/design-doc/buddy.md`
関連 issue: `#289`
関連 PR: `#358`（2026-04-27 merge 済み） / `#367`（buddy invite api、merge 済み） / `#401`（buddy status enum / invite code rename、merge 済み）

## status

- design doc 圧縮レビュー反映済み（buddy.md / home.md / 本 plan）
- 後続: design doc を起点とした issue 分解 / 実装 PR は別タスクで扱う

## 目的

mobile の buddy API design doc を、最新 proto の `MatchmakingService` 前提へ整理する。`HomePage` は `SubscribeMyMatchmakingStatus` から matchmaking status と buddy state を受け取り、バディ作成は招待コード / QR / 手入力 code と現在地で行う仕様を正とする。

## 対象範囲

- `mobile/docs/design-doc/buddy.md` の API 契約、状態、domain model、実装方針を整理する
- `mobile/docs/design-doc/home.md` の page-level state と buddy state 参照を整理する
- 必要に応じて関連 mobile docs の参照だけを更新する

## スコープ外

- Flutter 実装、package 追加、生成コード更新
- backend / proto / ml の変更
- `user_id` 直接指定によるバディ作成導線
- 候補検索、一覧表示、ユーザー選択 UI
- app link / deep link / Web fallback の本番実装
- analytics event 追加
- commit / PR 作成

## 前提

- buddy API は `proto/public/matchmaking/v1/matchmaking.proto` の `MatchmakingService` に統合されている
- 使用する RPC は `CreateMyInviteCode` / `CreateBuddyByInviteCode` / `DeleteMyBuddy`
- 現在の buddy 状態は `SubscribeMyMatchmakingStatusResponse.buddy_status` / `buddy` から取得する
- `BuddyService` / `GetMyBuddy` / `CreateBuddy(buddy_user_id)` / `public.buddy.v1` 生成型は使わない
- `CreateMyInviteCodeRequest` と `CreateBuddyByInviteCodeRequest` は `latitude` / `longitude` を受け取る
- 招待コード発行とコード送信は、それぞれ action 実行直前に現在地を取得し、位置情報を使い回さない
- `CreateBuddyByInviteCode` / `DeleteMyBuddy` 成功直後も local state を optimistic update せず、後続 stream event を正とする
- MVP の QR payload は raw 6 桁 code とし、app 内 scanner または手入力を正規導線にする
- `MatchmakingApiService` は単一 service とし、`BuddyApiService` は新設しない
- `MyBuddy` は `MyBuddyStatus status` / `BuddyInfo? buddy` を持ち、`success` のときだけ `buddy` を持つ
- buddy action state は `createMyInviteCodeActionProvider` / `createBuddyByInviteCodeActionProvider` / `deleteMyBuddyActionProvider` の 3 本に分ける
- linked 相手の表示情報は `Buddy.buddy_user_id` から `UserService.GetUserProfile` で取得し、`buddyUserId` 単位でメモ化する
- 削除前には `ConfirmAlertDialogSheet` で確認する

## 実施ステップ

1. `buddy.md` を API 契約、状態、domain model、action provider、テスト観点に絞って整理する
2. `home.md` を HomePage の page-level state、stream 合流、待機人数、buddy state 参照に絞って整理する
3. doc 間の責務重複をなくし、buddy action 詳細は `buddy.md`、HomePage stream 管理は `home.md` へ寄せる
4. 古い API 名、履歴説明、実装に不要な PR 差分説明が残っていないか確認する

## 検証観点

- `buddy.md` が `CreateMyInviteCode` / `CreateBuddyByInviteCode` / `DeleteMyBuddy` を正としている
- `buddy.md` が `CreateBuddy` / `BuddyService` / `GetMyBuddy` / `public.buddy.v1` に依存していない
- `buddy.md` が QR / 手入力 code と現在地を `CreateBuddyByInviteCode` に集約している
- `buddy.md` が `MyBuddyStatus.none` / `failed` / `success` と `buddy` presence の invariant を定義している
- `buddy.md` が optimistic update せず、stream 後続 event を正とする方針を定義している
- `buddy.md` が location permission、dialog scope autoDispose、action provider 3 本の責務を定義している
- `home.md` が `SubscribeMyMatchmakingStatus` を page-level state の source として定義している
- `home.md` が buddy action 詳細を二重定義せず `buddy.md` を参照している
- 待機人数 stream と `OverallMatchingStatus` の責務が `home.md` に残っている
- 3 docs から履歴メモ、重複説明、実装に不要な変更経緯が削られている

## 未確定事項

- なし

## 進捗メモ

- 旧前提では `proto/public/buddy/v1/buddy.proto` の `BuddyService` を参照していたが、最新 develop では削除済み。buddy API は `MatchmakingService` に統合された
- 招待コード / QR / 手入力 code + 現在地経由の作成方式は `#358` / `#367` / `#401` の merge により最新 develop で確定
- `MyBuddy` を `MyBuddyStatus status` / `BuddyInfo? buddy` に分けた経緯は `#401` の `buddy_status` enum 追加に対応するため
- 2026-04 design doc 圧縮: buddy.md 634 → 230 行、home.md 327 → 165 行、本 plan 167 → 80 行前後。error code 表、permission 委譲、`failed` SnackBar 観測点、再接続表示の責務を明示する形で残した
