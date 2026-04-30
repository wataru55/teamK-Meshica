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

- `MatchmakingStatus` mapper が `NONE` / `WAITING` を変換し、`UNSPECIFIED` / 未知値を例外にできる
- `UserActivityStatusRepositoryImpl` が `subscribeMyMatchmakingStatus` を継続購読し、status と valid buddy を `UserActivityStatus` に詰める
- buddy invalid response で `watchMyActivityStatus()` は最後の valid buddy を維持し、`watchMyBuddy()` は `ValidationException` を emit する
- `OverallMatchingStatusRepositoryImpl` が待機人数と `counted_at` を domain model に変換する
- 初回値が両方揃うまで loading、初回失敗では error になる
- 後続 stream failure では最後の値を維持して reconnecting 表示になる（待機人数のみバッジ近傍に補助文言を出し、activity 側は表示を変えない）
- `waiting` 受信時に `MatchmakingRoute` へ 1 回だけ遷移する
- 待機人数バッジが state 由来で更新され、数値がハードコードされていない
- 待機人数購読開始時に位置情報 permission / 取得が失敗した場合、page-level error と再試行 CTA に倒れる
- `MyBuddyStatus.failed` の遷移エッジで Home Controller が SnackBar を 1 回発火する（同一 `failed` の再 emit では発火しない）
- page-level loading / error が buddy action failure を巻き取らない
