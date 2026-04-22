# ホーム画面（mobile 観点）

> 関連 issue: #143 / #182
> 進捗・未確定事項・実施ステップ: `../../../docs/exec-plans/active/2026-04-22-mobile-home-page.md`

mobile 観点でホーム画面を定義するドキュメントです。UI 実装は `mobile/lib/presentation/pages/home/ui/` 配下で完成済みのため、本書では UI に重ねる画面状態、backend 結線、ドメインモデル、マッピング方針を扱います。マッチメイキング参加後の仕様は `matchmaking-mvp.md` を参照してください。

## 1. このタスクの目的

- `MatchmakingService.GetMyMatchmakingStatus` の結果に応じて、ホーム画面の表示と遷移を確定する
- ユーザー本人の活動状態と、サービス全体の集計値を別ドメインとして切り分け、Repository / UseCase / Controller の境界を明文化する

## 2. 今回の担当領域

- `mobile`

## 3. 今回編集してよい範囲

- `mobile/` 配下のみ
- backend / ml / proto への依存は `docs/exec-plans/active/2026-04-22-mobile-home-page.md` の未確定事項に記録し、直接編集しない

## 4. 参照する共通 docs

- `../../AGENTS.md`
- `../rules/architecture.md` / `../rules/layout.md` / `../rules/errors.md` / `../rules/coding.md`
- `../reference/DESIGN.md` / `../reference/routing.md` / `../reference/task_decomposition.md`
- `../../../docs/MVP_SCOPE.md` / `../../../docs/product-specs/mvp-core-flows.md`
- `../../../proto/public/matchmaking/v1/matchmaking.proto`
- `./matchmaking-mvp.md`

## 5. 今回扱う機能範囲

- `HomePage` Appear 時の `GetMyMatchmakingStatus` 実行と、`NONE` / `WAITING` / `UNSPECIFIED` の分岐
- `WAITING` 受信時の `MatchmakingRoute` 自動遷移
- 待機人数バッジ表示（`SubscribeWaitingUserCount` streaming RPC から初回値を取得）
- バディカード表示（MVP は CTA 無効）
- ユーザー活動状態・サービス全体集計値のドメイン定義と proto 生成型からのマッピング

UI（レイアウト、アニメーション、カラー適用）は実装済みのため、見た目の新規構築は扱いません。

## 6. 画面一覧

- `HomePage`（`lib/presentation/pages/home/ui/home_page.dart`）
  - `StatefulShellRoute` の中央タブ配下（`/home`）
  - Appear 時に `getMyMatchmakingStatus` を 1 回実行し、status に応じて現行 UI 描画または `MatchmakingRoute` への自動遷移を切り替える
  - マッチ開始 CTA 押下は現行どおり `MatchmakingRoute().push` を呼ぶ（`StartMatchmaking` 発火は `matchmaking-mvp.md` 所有）

## 7. ユーザージャーニー

1. ホームタブを開く
2. `getMyMatchmakingStatus` を 1 回実行し、応答待ちは loading を表示
3. `NONE` → 現行 UI を操作可能な状態で描画
4. マッチ開始 CTA 押下で `MatchmakingRoute` を `push`
5. `WAITING` → ホームを描画せず `MatchmakingRoute` へ自動遷移
6. `UNSPECIFIED` または通信失敗 → error 表示と再試行 CTA。再試行で再実行
7. バディカード CTA 押下は何も起きない（MVP 対象外）

## 8. 画面・状態

### `HomePage`

- `loading`: Appear 直後の `getMyMatchmakingStatus` 実行中。背景演出は維持しつつ、マッチ開始 CTA とバディ CTA を操作不可にする
- `success (NONE)`: 現行 UI を操作可能な状態で描画。CTA 押下で `MatchmakingRoute().push<void>(context)`
- `success (WAITING)`: ホームを描画せず `MatchmakingRoute` へ自動遷移。遷移発火までの極短期間は loading を維持
- `error`: 通信失敗および `UNSPECIFIED` 受信をまとめる。本文領域を error 表示 + 再試行 CTA に差し替える（背景演出は維持）
- `empty`: 発生しない扱い

## 9. UI 仕様

UI は実装済みのため追加の構築仕様は定義しません。見た目は `../reference/DESIGN.md` と現行実装を正とします。状態結線で変わるのは次に限定します。

- `loading` / `error` 時の CTA 操作可否
- `WAITING` 時の自動遷移
- 待機人数バッジ表示値を state 由来に差し替え（文言の見た目は現行踏襲、数値は presentation にハードコードしない）
- error 表示は現行 UI 構造を壊さず本文領域にメッセージと再試行 CTA を差し込む

新規の色・余白・フォントサイズは増やさず、必要なら `../reference/DESIGN.md` と `AppColorTokens` を先に更新します。

## 10. backend への依存

### マッチメイキング状態

- API: `MatchmakingService.GetMyMatchmakingStatus(GetMyMatchmakingStatusRequest)`
- client: `MatchmakingServiceClient.getMyMatchmakingStatus`
- response: `GetMyMatchmakingStatusResponse.status`（`UNSPECIFIED` / `NONE` / `WAITING`）
- 扱い:
  - `NONE` → 通常描画
  - `WAITING` → `MatchmakingRoute` 自動遷移
  - `UNSPECIFIED` → Repository で例外化せず DomainModel の `MatchmakingStatus.unknown` に変換し、View 側 data 分岐で error UI に倒す

### 待機人数

- API: `MatchmakingService.SubscribeWaitingUserCount(SubscribeWaitingUserCountRequest) returns (stream SubscribeWaitingUserCountResponse)`
- client: `MatchmakingServiceClient.subscribeWaitingUserCount` → `Stream<SubscribeWaitingUserCountResponse>`
- response フィールド: `SubscribeWaitingUserCountResponse.waitingUserCount`（`uint32`、Dart では `int`）
- MVP での扱い: ストリームの初回値（`.first`）を取得し `OverallMatchingStatus.waitingUserCount` に詰める。リアルタイム購読（ストリーム継続）は後続タスクで扱う

## 11. ドメインモデル

ドメイン情報は 2 つの集約に分ける。

- `UserActivityStatus`: ログイン中ユーザー本人の「今の活動状態」
- `OverallMatchingStatus`: サービス全体のマッチメイキング集計値

`Profile` が持つユーザー属性（名前・所属・bio・avatar）とは別軸で、将来 buddy 等の活動状態を追加する余地を名前で示す意図。特定画面に閉じた表示都合の値は画面 state 側に置く。

### `MatchmakingStatus`（enum）

- 配置: `lib/domain/model/matchmaking_status.dart`
- 値: `none` / `waiting` / `unknown`
- proto 生成 enum を Presentation に直接持ち込まないためのアプリ内正規型
- `UNSPECIFIED` と未来の未知値はすべて `unknown` に寄せる

### `UserActivityStatus`（freezed）

- 配置: `lib/domain/model/user_activity_status.dart`
- MVP フィールド: `MatchmakingStatus matchmakingStatus`
- 将来: `BuddyStatus` / `BuddyInfo?` 等。複数画面から参照する「ログイン中ユーザーの今の活動」を追加する判断基準で寄せる
- 取得責務: `UserActivityStatusRepository.getMyActivityStatus()` が複数 API の結果を集約する。MVP は matchmaking のみを source とする

### `OverallMatchingStatus`（freezed）

- 配置: `lib/domain/model/overall_matching_status.dart`
- MVP フィールド: `int? waitingUserCount`（取得失敗時は `null`）
- 将来: `totalMatchedToday` / `activePartyCount` 等、サービス全体の集計値
- 取得責務: `OverallMatchingStatusRepository.getOverallMatchingStatus()`。`OverallMatchingStatusApiService.subscribeWaitingUserCount()` の stream 初回値を mapper で `OverallMatchingStatus` に変換して返す

### `HomePageState`（freezed）

- 配置: `lib/presentation/pages/home/state/home_page_state.dart`
- Controller の `AsyncValue<HomePageState>` として扱う
- フィールド: `UserActivityStatus activityStatus` / `OverallMatchingStatus overallStatus`
- 派生 getter 例: `matchmakingStatus` / `waitingUserCount` / `shouldRedirectToMatchmaking` / `shouldShowErrorUi`
- 画面に閉じた表示整形（バッジ文言など）は `presentation/pages/home/extension/` の extension に置き、業務ロジックを混ぜない

## 12. proto ギャップ

| 欲しいもの | proto 状況 | mobile での扱い |
| --- | --- | --- |
| 全体の待機人数 | `SubscribeWaitingUserCount` streaming RPC として実装済み（#248） | `OverallMatchingStatusApiService.subscribeWaitingUserCount()` → stream 初回値 → `OverallMatchingStatus.waitingUserCount`。リアルタイム購読は後続タスク |

「推定マッチ成立までの目安時間」「自分の matchmaking 参加日時」は本画面の責務ではないため扱わない。

## 13. マッピング方針

- proto → DomainModel 変換は extension で行い、`lib/data/repository_impl/matchmaking_repository_mapper.dart` に配置（`profile_repository_mapper.dart` と同ポリシー）
- proto 生成型の import は `matchmaking_pb` alias に統一
- enum 変換は `switch` の default を `MatchmakingStatus.unknown` にし、proto 値追加でコンパイルを壊さない
- `UserActivityStatus` の組み立ては `UserActivityStatusRepositoryImpl` の責務。MVP は `MatchmakingRepository.getMyMatchmakingStatus()` の結果を詰めるのみ
- `OverallMatchingStatus` の組み立ては `OverallMatchingStatusRepositoryImpl` の責務。`OverallMatchingStatusApiService.subscribeWaitingUserCount(SubscribeWaitingUserCountRequest()).first` を呼び、`SubscribeWaitingUserCountResponse.waitingUserCount` を `OverallMatchingStatus(waitingUserCount: ...)` に詰める。mapper は `overall_matching_status_repository_mapper.dart` に配置する
- Controller は `FetchMyActivityStatusUseCase` と `FetchOverallMatchingStatusUseCase` を `Future.wait` で並行呼び出しし、`HomePageState` に合流。UseCase は Repository ごとに 1 対 1 で対応させ、束ねる UseCase は作らない
- 例外変換は `ProfileRepositoryImpl` と同じ `Error.throwWithStackTrace(mapRepositoryException(e, st), st)` を踏襲。`UNSPECIFIED` は例外化せず `MatchmakingStatus.unknown` として Presentation へ渡す

## 14. 追加ファイル

既存 profile feature の配置に倣う。命名が `layout.md` と乖離する場合は `layout.md` を優先する。

```text
lib/
├── domain/
│   ├── model/
│   │   ├── matchmaking_status.dart
│   │   ├── user_activity_status.dart
│   │   └── overall_matching_status.dart
│   ├── repository_interface/
│   │   ├── matchmaking_repository.dart
│   │   ├── user_activity_status_repository.dart
│   │   ├── overall_matching_status_repository.dart
│   │   └── providers.dart                                  # Provider 追記
│   └── usecase/
│       ├── fetch_my_activity_status_use_case.dart
│       ├── fetch_overall_matching_status_use_case.dart
│       └── providers.dart                                  # Provider 追記
├── data/
│   ├── service/
│   │   ├── matchmaking_api_service.dart
│   │   ├── matchmaking_api_service_connect.dart
│   │   ├── overall_matching_status_api_service.dart        # subscribeWaitingUserCount を公開
│   │   ├── overall_matching_status_api_service_connect.dart
│   │   └── providers.dart                                  # Provider 追記
│   └── repository_impl/
│       ├── matchmaking_repository_mapper.dart
│       ├── matchmaking_repository_impl.dart
│       ├── user_activity_status_repository_impl.dart
│       ├── overall_matching_status_repository_mapper.dart  # proto response → OverallMatchingStatus
│       ├── overall_matching_status_repository_impl.dart    # stream 初回値を取得
│       └── fake/
│           ├── mock_matchmaking_repository.dart
│           ├── mock_user_activity_status_repository.dart
│           └── mock_overall_matching_status_repository.dart
└── presentation/
    └── pages/home/
        ├── extension/
        │   └── home_page_state_badge_text.dart             # バッジ文言整形
        ├── state/
        │   ├── home_page_controller.dart
        │   └── home_page_state.dart
        └── ui/                                             # 既存維持
```

- `MatchmakingApiService` は本書では `getMyMatchmakingStatus` のみ公開。将来 `StartMatchmaking` / `CancelMatchmaking` を同 service に追加する前提で interface を閉じすぎない
- `OverallMatchingStatusApiService` は本書では `subscribeWaitingUserCount` のみ公開
- `MockMatchmakingRepository` は `MatchmakingStatus.none` を即時返す最小実装
- `MockOverallMatchingStatusRepository` は `OverallMatchingStatus(waitingUserCount: 248)` を即時返す最小実装
- `lib/di/mock_overrides.dart` に 3 つの Repository provider override と `overallMatchingStatusApiServiceProvider` の override を追加する

## 15. 実装方針

- `HomePage` は `StatelessWidget` → `HookConsumerWidget` に差し替え、現行 UI 構造と `_HomePageLayoutMetrics` は維持する
- Controller が 2 UseCase を `Future.wait` で並行呼び出しし、`HomePageState` を合流。片方でも失敗したら `AsyncValue.error`
- View は `AsyncValue.when` で loading / error / data を分岐。data 分岐内で `matchmakingStatus == MatchmakingStatus.unknown` を error UI に倒す
- `WAITING` 時の自動遷移は `ref.listen` 経由で `MatchmakingRoute().push`（戻りで `HomePage` に戻れる形）。Controller 側で発火を 1 回に抑制してループを防ぐ
- 再試行 CTA は Controller の再試行メソッドから 2 UseCase を再実行する
- マッチ開始 CTA は現行のハンドラを保ち、`loading` / `error` 時のみ無効化
- バディカード CTA は UI 構造を残して `onPressed: () {}` を維持
- 待機人数バッジは `_HeroCopy` の固定文言「現在 248 名が待機中」をやめ、`overallStatus.waitingUserCount` 由来の派生値へ差し替える
- `OverallMatchingStatusRepositoryImpl` は `subscribeWaitingUserCount().first` で初回値のみ取得する。ストリームの継続購読（リアルタイム更新）は本書では扱わない
- 画面表示中の再フェッチ（pull to refresh、resume hook）は扱わない

## 16. テスト観点

### ユニット

- `MatchmakingStatusMapper.toDomain()` が `NONE` / `WAITING` / `UNSPECIFIED` / 未知値を正しく変換する
- `MatchmakingRepositoryImpl` が成功時に DomainModel を返し、失敗時に `mapRepositoryException` 経由で `AppException` を throw する
- `UserActivityStatusRepositoryImpl` が matchmaking 結果を `UserActivityStatus` に詰めて返す
- `OverallMatchingStatusRepositoryImpl` が `subscribeWaitingUserCount().first` を呼び、`OverallMatchingStatus(waitingUserCount: ...)` を返す
- 2 UseCase が Repository の戻り値をそのまま返す
- Mock Repository 群が interface の全メソッドを実装し最小 stub 値を返す

### Controller / Widget

- Appear 時に 2 UseCase がそれぞれ 1 回ずつ呼ばれる
- 両方成功で `AsyncValue.data(HomePageState)`、いずれか失敗で `AsyncValue.error`
- 再試行で 2 UseCase が再実行される
- `loading` 時にマッチ開始 CTA とバディ CTA が操作不可
- `none` で現行 UI が描画される
- `waiting` で `MatchmakingRoute` へ 1 度だけ遷移し、戻ったあと遷移ループしない
- `waiting` 中に通常コンテンツがユーザーに見えない
- `unknown` と通信失敗で error 表示と再試行 CTA
- マッチ開始 CTA 押下で `MatchmakingRoute().push` が発火し、`StartMatchmaking` / `CancelMatchmaking` は発火しない
- バディカード CTA 押下で遷移や RPC が発生しない
- バッジが `overallStatus.waitingUserCount` 由来で描画され、数値が presentation にハードコードされていない

## 17. 今回やらないこと

- 現行 UI の作り直し
- バディ機能の結線
- `SubscribeWaitingUserCount` ストリームの継続購読（リアルタイム待機人数更新）
- `StartMatchmaking` / `CancelMatchmaking` の発火
- deep link / analytics / pull to refresh / foreground resume 再フェッチ
- bottom navigation やシェル構造の変更

## 18. エージェントに渡す指示の骨子

```text
前提:
- ホーム画面の mobile 仕様は mobile/docs/design-doc/home.md を正とする
- 進捗・未確定事項・実施ステップは docs/exec-plans/active/2026-04-22-mobile-home-page.md を参照する
- UI は mobile/lib/presentation/pages/home/ui/ 配下に実装済みなので作り直さない
- マッチメイキング参加後は mobile/docs/design-doc/matchmaking-mvp.md を参照する
- 編集可能なのは mobile/ 配下のみ
- backend / ml は別担当

やってほしいこと:
1. MatchmakingStatus / UserActivityStatus / OverallMatchingStatus DomainModel と mapper を追加する
2. MatchmakingApiService / OverallMatchingStatusApiService / 3 つの Repository / 2 つの UseCase を profile の構造に倣って追加する
3. data/repository_impl/fake/ に Mock を同時に追加し、di/mock_overrides.dart に override を結線する
4. HomePage を HookConsumerWidget へ差し替え、AsyncValue<HomePageState> を AsyncValue.when で分岐する
5. waiting 受信時に MatchmakingRoute への自動遷移を 1 度だけ発火させる
6. 待機人数バッジは overallStatus.waitingUserCount 由来で描画し、数値は presentation にハードコードしない
7. バディカードの onPressed は空ハンドラのままにする
8. backend 依存や未確定事項は exec-plan の未確定事項に追記する
```
