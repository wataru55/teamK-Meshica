# ホーム画面（mobile 観点）

> 関連 issue: #143 / #182
> 進捗・実施ステップ: `../../../docs/exec-plans/active/2026-04-22-mobile-home-page.md`

mobile のホーム画面に重ねる page-level state、backend 結線、ドメインモデル、マッピング方針を定義する。UI の見た目は `mobile/lib/presentation/pages/home/ui/` の既存実装を正とし、バディカードの action / view-local state は `buddy.md` が所有する。

## 1. 目的と範囲

- `SubscribeMyMatchmakingStatus` の stream 結果から、ホームの表示、`MatchmakingRoute` 自動遷移、バディ状態を確定する
- ユーザー本人の活動状態（matchmaking status + buddy state）と、サービス全体の待機人数を別ドメインとして扱う
- 初回 loading / error と、初回成功後の再接続表示を固定する

スコープ外:

- 現行 UI の作り直し
- バディカードの招待コード / QR / コード入力 / 解除 action 詳細（`buddy.md`）
- `StartMatchmaking` / `CancelMatchmaking` の発火（`matchmaking-mvp.md`）
- deep link / analytics / pull to refresh / foreground resume 再取得

## 2. 参照

- `./buddy.md`: バディカード表示、招待コード / QR / コード入力 action、buddy view-local failure
- `./location.md`: 待機人数取得時の現在地取得と error 方針
- `./matchmaking-mvp.md`: マッチメイキング参加後の仕様
- `../reference/DESIGN.md` / `../reference/routing.md`
- `../../../proto/public/matchmaking/v1/matchmaking.proto`

## 3. 画面と状態

### HomePage

- 配置: `lib/presentation/pages/home/ui/home_page.dart`
- Route: `StatefulShellRoute` の中央タブ配下（`/home`）
- `MatchmakingRoute` は top-level の `/matchmaking` で、ホームの上に重ねて表示する
- Appear 時に `subscribeMyMatchmakingStatus` と `subscribeWaitingUserCount` を購読する
- マッチ開始 CTA は現行どおり `MatchmakingRoute().push` を呼ぶ
- バディカードへは `HomePageState.activityStatus.myBuddy` を渡す

| 状態 | 条件 | 表示 / 振る舞い |
| --- | --- | --- |
| `loading` | activity status または待機人数の初回値待ち | 背景演出は維持し、マッチ開始 CTA とバディ CTA を無効化 |
| `success (none)` | `MatchmakingStatus.none` | 現行 UI を表示。stream 更新で待機人数と buddy state を更新 |
| `success (waiting)` | `MatchmakingStatus.waiting` | ホーム本文を見せず `MatchmakingRoute` へ 1 回だけ自動遷移 |
| `success (buddy failed)` | `MyBuddyStatus.failed` への遷移エッジ | 未連携カードと CTA は維持しつつ、`AppSuccessSnackBar` の error variant で 1 回だけ通知（観測点は本書 §9 Home Controller） |
| `reconnecting` | 初回成功後に片方の stream が失敗 | 最後の値を維持し、再接続中表示を出す（待機人数側のみバッジ近傍に文言。activity 側は再接続中も現行 UI のまま、ユーザー向け表示は出さない） |
| `error` | 初回取得前の通信失敗、待機人数初回失敗 | 本文領域を error + 再試行 CTA に差し替える |

- `HomePage`（`lib/presentation/pages/home/ui/home_page.dart`）
  - `StatefulShellRoute` の中央タブ配下（`/home`）
  - Appear 時に `getMyMatchmakingStatus` を 1 回実行し、status に応じて現行 UI 描画または `MatchmakingRoute` への自動遷移を切り替える
  - マッチ開始 CTA 押下は現行どおり `MatchmakingRoute().push` を呼ぶ（`StartMatchmaking` 発火は `matchmaking-mvp.md` 所有）
  - message event の購読責務は持たない。認証済み main shell の `MessageEventsLifecycle` が session scope の共有購読を維持する

## 4. ユーザージャーニー

1. ホームタブを開く
2. activity status と待機人数の stream 購読を開始する
3. 両方の初回値が揃うまで loading を表示する
4. `none` なら現行 UI、バディカード、待機人数バッジを描画する
5. `waiting` なら `MatchmakingRoute` へ自動遷移する
6. 初回表示後の stream 失敗では最後の値を維持し、自動再接続する
7. 再試行 CTA では両 stream の購読を再開する

## 5. UI 結線

- 既存レイアウト、色、余白、フォントは変更しない
- loading / error 時は CTA を無効化する
- `waiting` 時は遷移発火まで loading 相当を維持する
- 待機人数バッジは `overallStatus.waitingUserCount` 由来にし、数値を presentation にハードコードしない
- 待機人数の `lastUpdatedAt` と再接続中の補助文言（`isWaitingCountReconnecting == true` のとき）をバッジ近傍に表示する
- activity status の再接続中（`isActivityStatusReconnecting == true`）はユーザー向け表示を出さず、最後の値で UI を維持する
- バディカードの linked / unlinked 表示は `UserActivityStatus.myBuddy` 由来にする。action 詳細は `buddy.md` に従う

## 6. API 契約

### ユーザー活動状態

- API: `MatchmakingService.SubscribeMyMatchmakingStatus`
- client: `MatchmakingServiceClient.subscribeMyMatchmakingStatus`
- response: `status`, `buddy_status`, `optional buddy`
- `status` mapping:
  - `NONE` -> `MatchmakingStatus.none`
  - `WAITING` -> `MatchmakingStatus.waiting`
  - `UNSPECIFIED` / 未知値 -> `UnknownDomainException`
- `buddy_status` / `buddy` mapping は `buddy.md` の `MyBuddy` 契約に従う
- buddy fields の contract error は `watchMyBuddy()` 側だけに流し、HomePage の page-level error にはしない

### 待機人数

- API: `MatchmakingService.SubscribeWaitingUserCount`
- client: `MatchmakingServiceClient.subscribeWaitingUserCount`
- request: `latitude`, `longitude`
- response: `waitingUserCount`, `counted_at`
- 購読開始前に `FetchCurrentDeviceLocationUseCase` で現在地を取得する。permission NG / 取得失敗時は `OverallMatchingStatus` を取得せず page-level error に倒し、再試行 CTA から再開する。reason 別 UX は `location.md` に従う
- `counted_at` 未設定は `ValidationException`
- `lastUpdatedAt` の単調性は backend 側に委ね、mobile では受信した `counted_at` をそのまま採用する
- 初回成功後の stream failure では最後の `OverallMatchingStatus` を維持して自動再接続する

## 7. ドメインモデル

- `MatchmakingStatus` (`lib/domain/model/matchmaking_status.dart`): `none`, `waiting`
- `UserActivityStatus` (`lib/domain/model/user_activity_status.dart`): `MatchmakingStatus matchmakingStatus`, `MyBuddy myBuddy`
- `OverallMatchingStatus` (`lib/domain/model/overall_matching_status.dart`): `int waitingUserCount`, `DateTime lastUpdatedAt`
- `HomePageState` (`lib/presentation/pages/home/state/home_page_state.dart`): `activityStatus`, `overallStatus`, `isActivityStatusReconnecting`, `isWaitingCountReconnecting`

`MyBuddy` / `MyBuddyStatus` / `BuddyInfo` の定義オーナーは `buddy.md`。

## 8. Repository / UseCase

- `MatchmakingApiService` は `MatchmakingServiceClient` を 1 対 1 で扱う。buddy 関連 RPC も同 service に追加し、`BuddyApiService` は新設しない
- `UserActivityStatusRepository.watchMyActivityStatus()` は `Stream<UserActivityStatus>` を返す
- `UserActivityStatusRepository.watchMyBuddy()` は同じ upstream から buddy 部分だけを投影し、buddy contract error を buddy view 側へ流す
- 2 つの stream は `subscribeMyMatchmakingStatus` upstream を共有し、片方の error がもう片方を巻き込まないようにする
- `OverallMatchingStatusRepository.watchOverallMatchingStatus()` は `subscribeWaitingUserCount` を domain model へ変換して返す
- UseCase は Repository と 1 対 1 にする: `WatchMyActivityStatusUseCase`, `WatchMyBuddyUseCase`, `FetchOverallMatchingStatusUseCase`

## 9. Controller 方針

- Home Controller は activity status と待機人数の 2 stream を購読して `AsyncValue<HomePageState>` に合流する
- 初回値が両方揃ったら `AsyncValue.data`、初回成功前に失敗したら `AsyncValue.error`
- 初回成功後の stream error では最後の値を保持し、該当する reconnecting flag を `true` にして再接続する
- `MatchmakingStatus.waiting` の自動遷移は `ref.listen` で 1 回だけ発火する
- `status` の contract error は Repository 境界で例外にし、初回取得前なら page-level error UI に倒す
- `HomePageState.activityStatus.myBuddy.status` の `failed` 遷移エッジを `ref.listen` で観測し、`AppSuccessSnackBar` の error variant を 1 回出す（同一 `failed` の再 emit では出さない）。SnackBar 観測点は Home Controller 側に置き、buddy view Controller 側では観測しない
- buddy view-local error（profile join、buddy contract violation）は Home Controller では保持しない

## 10. 追加ファイル

```text
lib/
├── domain/
│   ├── model/
│   │   ├── matchmaking_status.dart
│   │   ├── user_activity_status.dart
│   │   └── overall_matching_status.dart
│   ├── repository_interface/
│   │   ├── user_activity_status_repository.dart
│   │   └── overall_matching_status_repository.dart
│   └── usecase/
│       ├── watch_my_activity_status_use_case.dart
│       ├── watch_my_buddy_use_case.dart
│       └── fetch_overall_matching_status_use_case.dart
├── data/
│   ├── service/matchmaking_api_service.dart
│   └── repository_impl/
│       ├── matchmaking_repository_mapper.dart
│       ├── user_activity_status_repository_impl.dart
│       ├── overall_matching_status_repository_mapper.dart
│       ├── overall_matching_status_repository_impl.dart
│       └── fake/
│           ├── mock_user_activity_status_repository.dart
│           └── mock_overall_matching_status_repository.dart
└── presentation/pages/home/
    ├── extension/home_page_state_badge_text.dart
    ├── state/home_page_controller.dart
    └── state/home_page_state.dart
```

`my_buddy.dart` / `buddy_info.dart` / buddy action provider 群は `buddy.md` が所有する。

## 11. テスト観点

- `HomePage` は `StatelessWidget` → `HookConsumerWidget` に差し替え、現行 UI 構造と `_HomePageLayoutMetrics` は維持する
- Controller が `FetchMyActivityStatusUseCase` を 1 回実行し、`FetchOverallMatchingStatusUseCase` の stream 購読を開始する。初回表示は両方の初回値が揃った時点で `HomePageState` を組み立てる
- View は `AsyncValue.when` で loading / error / data を分岐。data 分岐内で `matchmakingStatus == MatchmakingStatus.unknown` を error UI に倒す
- `WAITING` 時の自動遷移は `ref.listen` 経由で `MatchmakingRoute().push`（戻りで `HomePage` に戻れる形）。Controller 側で発火を 1 回に抑制してループを防ぐ
- 再試行 CTA は Controller の再試行メソッドから `getMyMatchmakingStatus` と待機人数 stream 購読を再開する
- マッチ開始 CTA は現行のハンドラを保ち、`loading` / `error` 時のみ無効化
- バディカード CTA は UI 構造を残して `onPressed: () {}` を維持
- 待機人数バッジは `_HeroCopy` の固定文言「現在 248 名が待機中」をやめ、`overallStatus.waitingUserCount` 由来の派生値へ差し替える。バッジ近傍に `overallStatus.lastUpdatedAt` 由来の最終更新時刻と再接続状態を表示する
- 待機人数 stream は初回表示成功後に失敗した場合でも最後の値を保持し、Controller で自動再接続する
- `HomePageController` は `SubscribeMyMessageEvents` を扱わない。home 表示中も message event を受け続ける必要があるため、購読寿命は `MainShellRouteData` 配下の `MessageEventsLifecycle` が支える
- 画面表示中の再フェッチ（pull to refresh、resume hook）は扱わない

## 16. テスト観点

### ユニット

- `MatchmakingStatusMapper.toDomain()` が `NONE` / `WAITING` / `UNSPECIFIED` / 未知値を正しく変換する
- `MatchmakingRepositoryImpl` が成功時に DomainModel を返し、失敗時に `mapRepositoryException` 経由で `AppException` を throw する
- `UserActivityStatusRepositoryImpl` が matchmaking 結果を `UserActivityStatus` に詰めて返す
- `OverallMatchingStatusRepositoryImpl` が `subscribeWaitingUserCount()` を継続購読し、各イベントを `OverallMatchingStatus(waitingUserCount: ...)` へ変換する
- `OverallMatchingStatusRepositoryImpl` が API 由来の最終更新時刻を `OverallMatchingStatus.lastUpdatedAt` へ正規化する
- `OverallMatchingStatusRepositoryMapper` が `waitingUserCount` 未設定時に `ValidationException` を投げる
- 2 UseCase が Repository の戻り値をそのまま返す（待機人数側は stream を返す）
- Mock Repository 群が interface の全メソッドを実装し最小 stub 値を返す

### Controller / Widget

- Appear 時に `FetchMyActivityStatusUseCase` が 1 回実行され、`FetchOverallMatchingStatusUseCase` の stream 購読が開始される
- 初回の activity status と待機人数が揃った時点で `AsyncValue.data(HomePageState)`、いずれかが初回成功前に失敗したら `AsyncValue.error`
- 再試行で activity status 取得と待機人数 stream 購読が再開される
- `loading` 時にマッチ開始 CTA とバディ CTA が操作不可
- `none` で現行 UI が描画される
- `waiting` で `MatchmakingRoute` へ 1 度だけ遷移し、戻ったあと遷移ループしない
- `waiting` 中に通常コンテンツがユーザーに見えない
- `unknown` と初回成功前の通信失敗で error 表示と再試行 CTA
- マッチ開始 CTA 押下で `MatchmakingRoute().push` が発火し、`StartMatchmaking` / `CancelMatchmaking` は発火しない
- バディカード CTA 押下で遷移や RPC が発生しない
- バッジが `overallStatus.waitingUserCount` 由来で描画され、数値が presentation にハードコードされていない
- stream の後続イベントで待機人数バッジが更新される
- stream が初回表示成功後に失敗した場合、最後の値と最終更新時刻を維持したまま再接続中表示へ切り替わり、自動再接続後に更新が再開する

## 17. 今回やらないこと

- 現行 UI の作り直し
- バディ機能の結線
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
