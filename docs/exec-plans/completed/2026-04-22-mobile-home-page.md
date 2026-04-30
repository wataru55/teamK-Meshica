# 実行計画: mobile ホーム画面

## 目的

`#143` のホーム画面を実データへ接続する。UI は `mobile/lib/presentation/pages/home/ui/` 配下に実装済みのため、`#182` の design doc を先に整え、後続で state / Repository / UseCase / ApiService を揃えて実データ結線まで進める。

## 対象範囲

- `mobile/docs/design-doc/home.md` を新規追加する（`#182`）
- `mobile/lib/domain/model/` にホーム画面で扱うドメインモデルを追加する
- `mobile/lib/domain/repository_interface/` `mobile/lib/domain/usecase/` に契約を追加する
- `mobile/lib/data/service/` `mobile/lib/data/repository_impl/` に impl / mapper / fake を追加する
- `mobile/lib/presentation/pages/home/state/` `extension/` を追加し、現行 UI を `HookConsumerWidget` で state 結線する
- 変更に対応する unit / widget test を `mobile/test/` に追加する

## スコープ外

- 現行 UI（レイアウト、アニメーション、カラー、余白、フォント）の作り直し
- バディカードの招待コード / QR / コード入力 action と submitting / failure 詳細（`mobile/docs/design-doc/buddy.md` が所有）
- `StartMatchmaking` / `CancelMatchmaking` の発火（`matchmaking-mvp.md` が所有）
- ホーム画面の analytics、deep link、pull to refresh、foreground resume 再フェッチ
- backend / ml / proto の変更

## 前提

- 仕様は `mobile/docs/design-doc/home.md` を正とする
- UI は実装済み。見た目は `mobile/docs/reference/DESIGN.md` と既存実装を正とする
- `public.matchmaking.v1.MatchmakingService.SubscribeMyMatchmakingStatus` は `status`（`UNSPECIFIED` / `NONE` / `WAITING`）に加えて `buddy_status`（`UNSPECIFIED` / `NONE` / `FAILED` / `SUCCESS`）/ `optional buddy` を返す。HomePage はこの stream を現在状態の source とし、バディ表示は `buddy_status` の遷移と `buddy` presence を `mobile/docs/design-doc/buddy.md` の `MyBuddy` 契約に沿って変換する
- `UNSPECIFIED` は Repository で例外化せず `MatchmakingStatus.unknown` として Presentation へ渡し、View 側 data 分岐で error UI に倒す
- 待機人数は `SubscribeWaitingUserCount(SubscribeWaitingUserCountRequest) returns (stream SubscribeWaitingUserCountResponse)` で取得する（#248 で実装済み）。MVP でも stream を継続購読し、ホーム画面の待機人数バッジへ反映する
- `SubscribeWaitingUserCountResponse.waitingUserCount` は proto3 scalar として常に値が入る前提。`counted_at` 未設定なら mobile 側 mapper で contract error として `ValidationException` に倒す
- 最終更新時刻は page state の受信時刻ではなく API 由来の `counted_at` を使う
- UseCase は Repository ごとに 1 対 1 で対応させる。待機人数側は stream を返し、Controller 側で購読と再接続を扱う

## issue 対応範囲

- `#182`: design doc 作成（本 PR）
- 後続 issue（未作成、`task_decomposition.md` の粒度に沿って分解予定）:
  - `MatchmakingStatus` enum / `UserActivityStatus` / `OverallMatchingStatus` DomainModel 追加
  - `MatchmakingApiService` と Connect 実装、mapper、provider（`subscribeMyMatchmakingStatus` / `subscribeWaitingUserCount` を同 service に集約）
  - `MatchmakingRepository` / `UserActivityStatusRepository` / `OverallMatchingStatusRepository` の interface / impl / fake
  - `WatchMyActivityStatusUseCase` / `WatchMyBuddyUseCase` / `FetchOverallMatchingStatusUseCase`
  - `HomePageState` / `HomePageController` と `HomePage` の `HookConsumerWidget` 化、`ref.listen` での自動遷移
  - `di/mock_overrides.dart` への override 追加

## 実施ステップ

1. issue、mobile docs、proto、既存 UI を確認し、ホーム画面で扱う責務と境界を確定する
2. `mobile/docs/design-doc/home.md` を新規追加し、画面状態・backend 依存・ドメイン設計・マッピング方針・追加ファイル・実装方針・テスト観点を明文化する
3. `mobile/docs/README.md` の一覧を更新する
4. 後続 issue を分解し、DomainModel → ApiService → Repository → UseCase → Controller → UI 結線の順で stacked PR に載せる
5. 結線後に unit / widget test、`flutter analyze`、mock ビルドで `MatchmakingStatus.none` / `waiting` / `unknown` の描画を確認する

## 検証観点

- `MATCHMAKING_STATUS_NONE` 受信時に現行 UI（ヒーローコピー、待機人数バッジ、CTA、バディカード）が操作可能で描画されること
- `MATCHMAKING_STATUS_WAITING` 受信時に `MatchmakingRoute` へ 1 度だけ自動遷移し、ホームへ戻ったあと遷移ループしないこと
- `MATCHMAKING_STATUS_UNSPECIFIED` と通信失敗がいずれも error 表示 + 再試行 CTA に倒れること
- 待機人数バッジが `OverallMatchingStatus.waitingUserCount` 由来で描画され、数値が presentation にハードコードされていないこと
- 最終更新時刻表示が `OverallMatchingStatus.lastUpdatedAt` 由来で描画され、画面側で受信時刻を別管理していないこと
- 待機人数 stream の後続イベントでバッジ表示が更新されること
- 初回表示成功後に待機人数 stream が切断された場合、最後の値と最終更新時刻を維持したまま再接続中表示となり、自動再接続後に更新が再開すること
- マッチ開始 CTA 押下で `MatchmakingRoute` へ `push` のみ発火し、`StartMatchmaking` / `CancelMatchmaking` は発火しないこと
- バディカードの linked / unlinked 表示が `UserActivityStatus.myBuddy` 由来で描画され、招待コード / QR / コード入力 action の詳細は `buddy.md` 側の設計に委譲されること
- `UserActivityStatusRepository` が `MatchmakingStatus.unknown` を受け取ったときに例外化しないこと

## 未確定事項

- `SubscribeWaitingUserCount` の再接続間隔と backoff 方針
- アプリ復帰時や foreground 戻り時に待機人数 stream を再購読するかどうか
- `OverallMatchingStatus` の将来拡張フィールド（`totalMatchedToday`、`activePartyCount` など）を proto 側で定義するか、presentation 固有の派生値で済ませるか
- `WAITING` 時の遷移を `HomePage` で行うか、シェル側（`MainTabScaffold` など）に寄せるか
- アプリ復帰時や foreground 戻り時の `subscribeMyMatchmakingStatus` 再購読戦略
- マッチ開始 CTA 押下から `StartMatchmaking` 発火までの受け渡し契約（ホーム側か、matchmaking 画面側か）
- ホーム画面専用 analytics event の粒度
- `loading` / `error` 時の error 表示レイアウトの細部
- `MATCHMAKING_STATUS_UNSPECIFIED` を backend が返す条件の明文化

## 進捗メモ

- 着手時点では `mobile/lib/presentation/pages/home/ui/` に UI 実装済み、state / Repository / UseCase / ApiService は未作成
- `_HeroCopy` の待機人数文言は「現在 248 名が待機中」がハードコード、`_MatchingStartButton` は `MatchmakingRoute().push` 済み。`_BuddyCard` の action 詳細は後続の buddy 設計で扱う
- `#182`: `mobile/docs/design-doc/home.md` と本 exec plan を追加し、ホーム画面の mobile 仕様を固定する
- `#248`（develop に merge 済み）: `SubscribeWaitingUserCount` streaming RPC が backend / proto / Flutter 生成コードに追加された。これにより待機人数は proto ギャップ解消済みとなり、MVP でも継続購読を前提に設計できる状態になった
