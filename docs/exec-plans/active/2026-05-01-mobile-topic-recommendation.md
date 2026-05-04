# 実行計画: mobile 話題レコメンド実装

## 目的

`mobile/docs/design-doc/topic-recommend.md` を正として、チャット画面の「話題のレコメンド」ボタンを `TopicRecommendationService.RequestTopicRecommendation` に接続する。

## 対象範囲

- `mobile/lib/data/` に TopicRecommendation API service と Repository 実装を追加する
- `mobile/lib/domain/` に outcome / Repository interface / UseCase / Provider を追加する
- `mobile/lib/presentation/pages/chat/` に一過性 Action Provider を追加し、`ChatPage` の話題ボタンへ接続する
- mock 起動用 repository と DI override を追加する
- mobile の unit / widget test を追加・更新する

## スコープ外

- backend / ml / proto の変更
- 話題候補カードや専用 timeline item の独自描画
- mobile 側での bot メッセージ生成（mock repository を除く）
- party 全体の rate limit 判定や 60 秒 cooldown
- analytics event の実装
- commit / push / PR 作成

## 前提

- `RequestTopicRecommendation` は server streaming RPC であり、mobile は terminal status まで待機する
- `SUCCEEDED` / `RATE_LIMITED` / `NO_TOPIC_FOUND` / `FAILED` は action 完了として扱い、結果表示は backend が DB に追加する bot メッセージへ委ねる
- `IN_PROGRESS` は待機継続、`UNSPECIFIED` と terminal status 未到達終了は client 側失敗として扱う
- 「お店の再レコメンド」ボタンは既存の `DestinationRecommendationService` 接続を維持する

## 実施ステップ

1. 既存のお店レコメンド実装と topic generated client の契約を確認する
2. TopicRecommendation の ApiService / Repository / DomainModel / UseCase / Provider を追加する
3. prod / mock override を追加し、mock 起動では chat stream へ bot 相当メッセージを流す
4. `requestTopicRecommendationActionProvider` を追加し、`ChatPage` の話題ボタンを接続する
5. topic ボタン実行中の spinner と二重押下防止を `ChatRecommendationActions` / `ChatBottomArea` に追加する
6. Repository / UseCase / Action Provider / ChatPage / mock repository のテストを追加する
7. format / analyze / 対象 test を実行し、必要な生成ファイルを更新する

## 検証観点

- route 由来の `partyId` が `RequestTopicRecommendationRequest.party_id` に入る
- `IN_PROGRESS` は完了扱いせず terminal status まで待つ
- `SUCCEEDED` / `RATE_LIMITED` / `NO_TOPIC_FOUND` / `FAILED` は local error にしない
- `UNSPECIFIED`、terminal status 未到達終了、stream failure は `AppException` 配下の一過性 error になる
- 話題レコメンド実行中は話題ボタンだけ無効化され、メッセージ送信とお店ボタンの既存挙動は保たれる
- 「お店の再レコメンド」押下では `TopicRecommendationService` を呼ばない
- mobile は本番実装で bot メッセージを生成しない

## 進捗メモ

- 2026-05-01: root / mobile docs、mobile rules、`topic-recommend.md`、既存お店レコメンド実装、topic generated client を確認して実装開始。
- 2026-05-01: TopicRecommendation の Data / Domain / DI / mock repository を追加。Repository で stream status を terminal outcome へ正規化し、Presentation へ generated 型を出さない構成にした。
- 2026-05-01: `requestTopicRecommendationActionProvider` を追加し、`ChatPage` の「話題のレコメンド」ボタンへ接続。実行中は話題ボタンのみ loading / disabled にする。
- 2026-05-01: Repository / UseCase / Action Provider / mock repository / ChatPage のテストを追加。`flutter analyze`、対象 test、生成物除外の format check、`scripts/lint_repo_rules.py` が通過。
